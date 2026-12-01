"""Seek-preview thumbnails made with ffmpeg."""
from __future__ import annotations

import hashlib
import shutil
import sys
import subprocess
import tempfile
from pathlib import Path

from PySide6.QtCore import QObject, Slot


def find_ffmpeg() -> str | None:
    """Bundled ffmpeg (release builds) first, then the one on PATH."""
    names = ["ffmpeg.exe", "ffmpeg"] if sys.platform == "win32" else ["ffmpeg"]
    base = getattr(sys, "_MEIPASS", None)
    if base:
        for n in names:
            for sub in ("bin", "."):
                c = Path(base) / sub / n
                if c.exists():
                    return str(c)
    return shutil.which("ffmpeg")


class Thumbnailer(QObject):
    def __init__(self, parent=None):
        super().__init__(parent)
        self._dir = Path(tempfile.gettempdir()) / "vplay-thumbs"
        self._dir.mkdir(exist_ok=True)
        self.ffmpeg = find_ffmpeg()

    @Slot(str, int, result=str)
    def frame(self, path: str, ms: int) -> str:
        """Return a file URL of a 320px-wide frame at ms (rounded to 2 s), or ''."""
        if not self.ffmpeg or not path:
            return ""
        sec = max(0, int(ms) // 2000 * 2)
        key = hashlib.sha1(f"{path}:{sec}".encode()).hexdigest()[:16]
        out = self._dir / f"{key}.jpg"
        if not out.exists():
            r = subprocess.run(
                [self.ffmpeg, "-v", "error", "-ss", str(sec), "-i", path, "-frames:v", "1",
                 "-vf", "scale=320:-2", "-y", str(out)],
                capture_output=True, timeout=10)
            if r.returncode != 0 or not out.exists():
                return ""
        return "file://" + str(out)
