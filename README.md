# vplay

A media player with a modern Qt/QML interface, built on libVLC (main engine) with ffmpeg for thumbnails and as a
fallback engine. The look follows Juxtopposed's VLC redesign (see [NOTICE.md](NOTICE.md)). Unofficial.

Unlike the project it learns from, vplay is not a fork of the VLC source tree: it is a small Python + PySide6 app
that uses the installed libVLC, so there is nothing big to build.

## Run (Arch Linux, Wayland/niri)

```sh
sudo pacman -S vlc python-pyside6 ffmpeg python-vlc git
git clone https://github.com/linuxkiller9000/vplay.git && cd vplay
python -m vplay /path/to/video.mp4
```

Or build the package: `cd packaging && makepkg -si` (PKGBUILD pulls the git source; `vplay` then runs from the menu or terminal).

Options: `--backend vlc|qt|auto` (auto uses libVLC when found, else QtMultimedia), `--selftest`, `--screenshot out.png`.

Keys: Space play/pause, Left/Right seek 5 s, Up/Down volume, F fullscreen, N/P next/previous, O open. Drop a file on the window.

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

The interface renders and matches the reference bar layout in an offscreen render (screenshot below). The libVLC
path has not been run in the build environment (no libVLC there); the QtMultimedia backend is what the tests use.

## Screenshots

![player](docs/screenshot-stage1.png)
![library](docs/screenshot-library.png)
![hotkeys](docs/screenshot-hotkeys.png)

## Licence

GPL-2.0-or-later. See [LICENSE](LICENSE) and [NOTICE.md](NOTICE.md).
