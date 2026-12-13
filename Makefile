# Apple Silicon, macOS 13+. The executable produces all picture and audio.
# The steps below only encode, tag and multiplex those two raw streams.
SHELL := /bin/bash
.DELETE_ON_ERROR:
SRC := $(wildcard *.s)
BIN := _build/vesper
CUTS := 0 78 144 171 222 309 381 450 531 606 696 786 876 966 1062 1146 1170 1194 1218 1242 1266 1290 1347
PARTS := $(patsubst %,_build/cut-%.mp4,$(CUTS))
FILM := VESPER-ASTRA-6.3-Reveal.mp4
FFMPEG := ffmpeg -y -hide_banner -loglevel error
COLOR := -colorspace bt709 -color_trc bt709 -color_primaries bt709
.PHONY: all film cover score
all: $(BIN)
film: $(FILM)
cover: VESPER-Cover.png
score: VESPER-Flight-Score.m4a

$(BIN): $(SRC) Makefile
	@mkdir -p _build
	xcrun clang -arch arm64 -mmacosx-version-min=13.0 -Wl,-x -o $@ main.s -framework CoreGraphics

_build/score.f32: $(BIN)
	$(BIN) audio > $@
	@test "$$(stat -f%z $@)" -eq 9216000

# Cuts sit at exact multiples of 50 ms so that the concat time base is exact.
_build/cut-%.mp4: $(BIN)
	@echo "Рендер с кадра $*"
	@set -eo pipefail; set -- $(CUTS) 1440; \
	while [ "$$1" != "$*" ]; do shift; done; \
	$(BIN) $* $$(($$2 - $$1)) 1 | $(FFMPEG) \
	-f rawvideo -pixel_format rgba -video_size 1080x1920 -framerate 60 -i pipe:0 \
	-vf 'scale=out_color_matrix=bt709:out_range=tv:flags=accurate_rnd+full_chroma_int,format=yuv420p,setsar=1' \
	-color_primaries bt709 -colorspace bt709 -color_trc bt709 \
	-c:v libx264 -preset medium -crf 16 -threads 3 -g 120 -movflags +faststart -an $@; \
	test "$$(ffprobe -v error -show_entries stream=nb_frames -of csv=p=0 $@)" -eq $$(($$2 - $$1))

$(FILM): $(PARTS) _build/score.f32
	@printf "file 'cut-%s.mp4'\n" $(CUTS) > _build/reel.list
	$(FFMPEG) -f concat -safe 0 -i _build/reel.list -f f32le -ar 48000 -ac 2 -i _build/score.f32 \
	-map 0:v:0 -map 1:a:0 -c:v copy \
	-bsf:v h264_metadata=colour_primaries=1:transfer_characteristics=1:matrix_coefficients=1:video_full_range_flag=0 \
	$(COLOR) -af volume=-2.95dB -c:a aac -b:a 192k -ar 48000 -movflags +faststart \
	-metadata title="VESPER — ASTRA 6.3" $@
	@test "$$(ffprobe -v error -select_streams v -show_entries stream=nb_frames -of csv=p=0 $@)" -eq 1440

VESPER-Flight-Score.m4a: _build/score.f32
	$(FFMPEG) -f f32le -ar 48000 -ac 2 -i $< -af volume=-2.95dB -c:a aac -b:a 192k \
	-movflags +faststart -metadata title="VESPER — Отзвук" $@

VESPER-Cover.png: $(BIN)
	set -o pipefail; $(BIN) 90 1 1 | $(FFMPEG) -f rawvideo -pixel_format rgba \
	-video_size 1080x1920 -i pipe:0 -frames:v 1 -pix_fmt rgb24 -update 1 $@
