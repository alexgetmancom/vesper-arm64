# VESPER · ASTRA 6.3

**[▶ Watch on YouTube Shorts (24s)](https://www.youtube.com/shorts/xCjcrfxESbo)** · [28 frames](docs/contact-sheet.jpg)

One **116.5 KiB** program generates 1,440 frames and the score. The 91.7 MiB MP4 is **806×** its size.

<p align="center">
<a href="https://www.youtube.com/shorts/xCjcrfxESbo">
<img src="docs/frames/iris.jpg" width="19%" alt="Iris">
<img src="docs/frames/cathedral.jpg" width="19%" alt="Cathedral">
<img src="docs/frames/nave.jpg" width="19%" alt="Stained glass">
<img src="docs/frames/raven.jpg" width="19%" alt="Raven">
<img src="docs/frames/flock.jpg" width="19%" alt="ASTRA 6.3">
</a>
</p>

1080×1920 · 60 fps · H.264 · 48 kHz stereo AAC

ARM64 assembly, NEON and Core Graphics. No image or audio inputs.

## Render on Apple Silicon

macOS 13+ · Xcode Command Line Tools · FFmpeg with libx264

```sh
make -j4 film
open VESPER-ASTRA-6.3-Reveal.mp4
```

Clang 21 · 119,272 bytes excluding system libraries and FFmpeg. Code + Makefile · 84.2 KiB zipped.
