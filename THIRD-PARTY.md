# Third-party software in the release bundles

The release archives (Linux x86_64 tar.gz, Windows x64 zip) are self-contained. They include:

| Component | Licence | Source |
| --- | --- | --- |
| Python 3.12 runtime | PSF-2.0 | https://www.python.org |
| Qt 6 and PySide6 (Qt for Python) | LGPL-3.0 (Qt libraries as dynamic libraries) | https://www.qt.io, https://pypi.org/project/PySide6/ |
| FFmpeg libraries inside Qt Multimedia (playback engine) | LGPL-2.1-or-later | https://ffmpeg.org |
| `ffmpeg` command-line binary (seek-preview thumbnails, cover art). Linux: John Van Sickle static build (GPL-3.0-or-later). Windows: BtbN FFmpeg-Builds LGPL build. | GPL-3.0+ (Linux), LGPL-2.1+ (Windows) | https://johnvansickle.com/ffmpeg/ , https://github.com/BtbN/FFmpeg-Builds |
| python-vlc bindings (used only if VLC is installed) | LGPL-2.1-or-later | https://pypi.org/project/python-vlc/ |

libVLC / VLC itself is **not** bundled. If VLC is installed on the system, vplay prefers it automatically; otherwise it
uses the bundled Qt/FFmpeg engine.

Source for the bundled FFmpeg binaries is available from the links above (the builds are unmodified). The vplay source
(GPL-2.0-or-later) is at https://github.com/linuxkiller9000/vplay. Full licence texts for Qt, FFmpeg and Python are
available from their projects; the licence of each is as listed above.
