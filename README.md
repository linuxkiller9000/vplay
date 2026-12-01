# vplay

A media player with a modern Qt/QML interface, following Juxtopposed's VLC redesign. Unofficial. It is a small
Python + PySide6 app, not a fork of the VLC source tree. libVLC is used when present, otherwise it falls back to
QtMultimedia/ffmpeg. The downloadable builds bundle everything, so you install nothing else.

![vplay player](docs/screenshot-stage1.png)

## Design source and video

The look (layout, sizes, colours, icons) comes from Juxtopposed's redesign, shown in the video
[I Redesigned VLC After 25 Years](https://www.youtube.com/watch?v=ERFeOgqk324). The design is their work. See
[NOTICE.md](NOTICE.md) for credits and licence notes.

[![I Redesigned VLC After 25 Years](https://img.youtube.com/vi/ERFeOgqk324/hqdefault.jpg)](https://www.youtube.com/watch?v=ERFeOgqk324)

## Screenshots

Offscreen renders of the real UI (1280x720).

| Player | Library / queue |
| --- | --- |
| ![player](docs/screenshot-stage1.png) | ![library](docs/screenshot-library.png) |
| **Quick settings sidebar** | **Subtitles popover** |
| ![sidebar](docs/screenshot-sidebar.png) | ![subtitles](docs/screenshot-subtitles.png) |
| **Settings** | **Hotkeys** |
| ![settings](docs/screenshot-settings.png) | ![hotkeys](docs/screenshot-hotkeys.png) |

## Install

Downloads are large (about 190 to 240 MB each, they bundle Qt and ffmpeg). Use wifi on a limited plan.
Latest release: [v0.1.6](https://github.com/linuxkiller9000/vplay/releases/tag/v0.1.6).

### Arch Linux (PKGBUILD)

```sh
mkdir vplay && cd vplay && curl -LO https://raw.githubusercontent.com/linuxkiller9000/vplay/main/packaging/PKGBUILD && makepkg -si
```

Or from a checkout / the single script: [`build.sh`](build.sh) does the same thing (`./build.sh`), reuses a bundle you
already downloaded (`./build.sh --bundle vplay-linux-x86_64.tar.gz`), can just build the package (`--no-install`),
run from source without installing (`--run`, needs `pacman -S pyside6 qt6-multimedia ffmpeg`), or remove it (`--uninstall`).

This installs the `vplay-bin` package (downloads the 237 MB Linux bundle once, pinned sha256) to `/opt/vplay`,
with `/usr/bin/vplay`, a desktop entry, icon and licences. The older build-from-source PKGBUILD is
[packaging/PKGBUILD-git](packaging/PKGBUILD-git). Avoid cloning the whole repo on a metered connection, old build
files make it large; use `git clone --depth 1`.

### Windows (setup wizard)

Download `vplay-windows-x64-setup.exe` (191 MB) from the [v0.1.6 release](https://github.com/linuxkiller9000/vplay/releases/tag/v0.1.6).
It has a licence page, folder choice, Start Menu shortcut, optional desktop icon and an uninstaller, and installs
per user without admin rights. It is unsigned, so SmartScreen warns: click More info, then Run anyway.

### Portable builds

- Linux x86_64: `vplay-linux-x86_64.tar.gz` (237 MB), then `tar xf vplay-linux-x86_64.tar.gz && ./vplay/vplay`
- Windows x64: `vplay-windows-x64.zip` (229 MB), unzip and run `vplay.exe`

### From source

```sh
sudo pacman -S vlc python-pyside6 ffmpeg python-vlc git
git clone --depth 1 https://github.com/linuxkiller9000/vplay.git && cd vplay
python -m vplay /path/to/video.mp4
```

Options: `--backend vlc|qt|auto` (auto uses libVLC when found, else QtMultimedia), `--selftest`, `--screenshot out.png`.

## Releases and tags

| Release | Notes |
| --- | --- |
| [v0.1.6](https://github.com/linuxkiller9000/vplay/releases/tag/v0.1.6) | Windows setup wizard, Arch PKGBUILD (`vplay-bin`) |
| [v0.1.5](https://github.com/linuxkiller9000/vplay/releases/tag/v0.1.5) | First self-contained Linux and Windows bundles |
| [v0.1.4](https://github.com/linuxkiller9000/vplay/tree/v0.1.4), [v0.1.3](https://github.com/linuxkiller9000/vplay/tree/v0.1.3), [v0.1.2](https://github.com/linuxkiller9000/vplay/tree/v0.1.2), [v0.1.1](https://github.com/linuxkiller9000/vplay/tree/v0.1.1), [v0.1.0](https://github.com/linuxkiller9000/vplay/tree/v0.1.0) | Early tags from failed release builds. No release page or downloads, use v0.1.6. |

All tags: https://github.com/linuxkiller9000/vplay/tags

## Keys

Space play/pause, Left/Right seek 5 s, Up/Down volume, F fullscreen, N/P next/previous, O open, K hotkeys. Drop a file on the window.

## Roadmap (same phases as the redesign)

- [x] **Phase 1** Design tokens (Figma colours) and icon set (206 icons)
- [x] **Phase 2** Bottom bar: previous / play / next, seek bar with ffmpeg frame preview, cone volume slider, time labels, rounded video frame
- [x] **Phase 3** Top bar: title, window buttons, fullscreen, auto-hide, picture-in-picture (small always-on-top window; compositors may ignore the hint)
- [x] **Phase 4** Audio and subtitle popovers with track switching and subtitle file loading
- [x] **Phase 5** Four-tab quick settings sidebar: subtitles, audio, video placeholder text, playback speed
- [x] **Phase 6** Queue panel, music mode (cover art), stream manager with saved URLs
- [x] **Phase 7** Hotkeys dialog (K), settings (engine, auto-hide, default volume), first-run welcome

Reference frames are in [docs/reference](docs/reference).

## Status

Tested in CI: unit tests (including Qt playback), offscreen UI renders, and smoke tests of the Linux bundle, the
Windows exe and installer, and the Arch package on clean machines. Not tested: the libVLC path, a real
Wayland/niri session, real audio output, real Windows hardware.

## Licence and credits

GPL-2.0-or-later. See [LICENSE](LICENSE), [NOTICE.md](NOTICE.md) and [THIRD-PARTY.md](THIRD-PARTY.md).
Credits: Juxtopposed (design), Olmo-Gutierrez ([VLC-juxtopposed](https://github.com/Olmo-Gutierrez/VLC-juxtopposed), icons and tokens, GPL-2.0), VideoLAN (VLC/libVLC), Qt/PySide6, ffmpeg.
The Figma icon licence is unconfirmed.
