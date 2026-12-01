# Notices and credits

vplay is an unofficial fan implementation. It is not affiliated with or endorsed by VideoLAN or Juxtopposed.

- **Design:** the layout, sizes, colours and icons come from the community Figma file "VLC Redesign" shown in
  Juxtopposed's video *I Redesigned VLC After 25 Years* (https://www.youtube.com/watch?v=ERFeOgqk324).
  The design is Juxtopposed's work. The Figma file's licence has not been confirmed; check it before reusing the
  icons or colours outside this project.
- **Design assets and reference:** the 206 icons (`vplay/assets/icons`), the colour tokens (`vplay/assets/tokens.json`)
  and the reference images (`docs/reference`) were collected by Olmo-Gutierrez in
  https://github.com/Olmo-Gutierrez/VLC-juxtopposed (GPL-2.0), and are used here under the same GPL.
  Roadmap and phase breakdown follow that project's README.
- **VLC / libVLC:** by the VideoLAN community. VLC is GPLv2 (or later), libVLC is LGPLv2 (or later).
  vplay uses libVLC through python-vlc (LGPL) as its main playback engine.
- **ffmpeg:** used for seek-preview thumbnails and as a playback fallback through QtMultimedia (LGPL/GPL).
- **Qt / PySide6:** LGPLv3.

vplay itself is released under the GNU General Public License, version 2 or (at your option) any later version.
