# VESPER · ASTRA 6.3

A red iris becomes an eclipse. A raven flies into a flock that freezes midair. Only when the camera swings around do the birds spell **ASTRA 6.3**.

<p align="center">
<img src="docs/frames/iris.jpg" width="19%" alt="Crimson iris">
<img src="docs/frames/cathedral.jpg" width="19%" alt="Cathedral under an eclipse">
<img src="docs/frames/nave.jpg" width="19%" alt="Stained glass">
<img src="docs/frames/raven.jpg" width="19%" alt="Raven in flight">
<img src="docs/frames/flock.jpg" width="19%" alt="ASTRA 6.3 in ravens">
</p>

**24 s · 1080 × 1920 · 60 fps · H.264 · 48 kHz stereo AAC**

[View 28 frames](docs/contact-sheet.jpg)

Written in ARM64 assembly, VESPER uses Core Graphics and NEON to render each frame and synthesizes its own score. It reads no images, fonts or audio samples.

## Render on Apple Silicon

Requires macOS 13+, Xcode Command Line Tools and FFmpeg with libx264.

```sh
make -j4 film
open VESPER-ASTRA-6.3-Reveal.mp4
```
