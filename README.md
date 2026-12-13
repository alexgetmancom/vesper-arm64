# VESPER · ASTRA 6.3

**One 116.5 KiB program** renders all 1,440 frames and synthesizes the stereo score. The **91.7 MiB MP4** is **806×** the size of the executable.

<p align="center">
<img src="docs/frames/iris.jpg" width="19%" alt="Iris">
<img src="docs/frames/cathedral.jpg" width="19%" alt="Cathedral">
<img src="docs/frames/nave.jpg" width="19%" alt="Stained glass">
<img src="docs/frames/raven.jpg" width="19%" alt="Raven">
<img src="docs/frames/flock.jpg" width="19%" alt="ASTRA 6.3">
</p>

**24 s · 1080 × 1920 · 60 fps · H.264 · 48 kHz stereo AAC**

[View 28 frames](docs/contact-sheet.jpg)

ARM64 assembly, NEON and Core Graphics. No image or audio inputs.

## Render on Apple Silicon

Requires macOS 13+, Xcode Command Line Tools and FFmpeg with libx264.

```sh
make -j4 film
open VESPER-ASTRA-6.3-Reveal.mp4
```

Apple Clang 21 produced a 119,272-byte binary, excluding system libraries and FFmpeg. A ZIP of just the 31 assembly files and Makefile is 84.2 KiB.
