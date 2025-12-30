# elgato-linux-playback

Low-latency Elgato capture card playback on Linux without OBS.

This project provides a Bash-based player for Elgato capture cards using mpv, V4L2, and PipeWire.  
It is designed for real-time preview and monitoring with minimal latency, while remaining compatible with OBS running at the same time.

---

## Features

- Low-latency video playback
- 1080p at 60 FPS support
- Windowed playback (not fullscreen)
- Multiple Elgato capture card detection
- Clean audio source selection (Elgato only)
- Audio works even when OBS is open
- No recording, no encoding overhead
- Simple Bash script, no daemon required

---

## Why This Exists

OBS is excellent for streaming and recording, but its preview is not always ideal for:
- Real-time console gaming
- Capture card monitoring
- Dual-PC or multi-device workflows

This script provides a lightweight alternative focused only on playback, resulting in lower latency and simpler setup.

---

## Requirements

- Linux
- PipeWire (PulseAudio compatible)
- mpv
- FFmpeg
- v4l2-ctl
- pactl

On most distributions, you can install dependencies with:

```bash
sudo pacman -S mpv ffmpeg v4l-utils pipewire-pulse


or 

```bash
sudo apt install mpv ffmpeg v4l-utils pipewire-audio
