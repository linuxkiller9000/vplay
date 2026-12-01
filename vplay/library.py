"""Stream bookmarks and music-mode cover art."""
from __future__ import annotations

import hashlib
import json
import shutil
import subprocess
import tempfile
from pathlib import Path

from PySide6.QtCore import QObject, QStandardPaths, Signal, Slot

AUDIO_EXT = {".mp3", ".flac", ".ogg", ".opus", ".m4a", ".aac", ".wav", ".wma", ".alac"}


def is_audio(path: str) -> bool:
    return Path(path).suffix.lower() in AUDIO_EXT


class Library(QObject):
    streamsChanged = Signal()

    def __init__(self, parent=None):
        super().__init__(parent)
        base = QStandardPaths.writableLocation(QStandardPaths.StandardLocation.AppConfigLocation) or str(Path.home() / ".config")
        self._file = Path(base) / "vplay" / "streams.json"
        self._streams: list[dict] = []
        try:
            self._streams = json.loads(self._file.read_text())
        except Exception:
            pass
        from .thumbs import find_ffmpeg
        self.ffmpeg = find_ffmpeg()
        self._dir = Path(tempfile.gettempdir()) / "vplay-covers"
        self._dir.mkdir(exist_ok=True)

    def _save(self):
        self._file.parent.mkdir(parents=True, exist_ok=True)
        self._file.write_text(json.dumps(self._streams, indent=1))
        self.streamsChanged.emit()

    @Slot(result="QVariantList")
    def streams(self):
        return list(self._streams)

    @Slot(str, str)
    def addStream(self, name: str, url: str):
        url = url.strip()
        if "://" not in url:
            return
        if any(s["url"] == url for s in self._streams):
            return
        self._streams.append({"name": name.strip() or url, "url": url})
        self._save()

    @Slot(int)
    def removeStream(self, i: int):
        if 0 <= i < len(self._streams):
            del self._streams[i]
            self._save()

    @Slot(str, result=bool)
    def isAudio(self, path: str) -> bool:
        return is_audio(path)

    @Slot(str, result=str)
    def cover(self, path: str) -> str:
        """Embedded cover art of an audio file as a file URL, or ''."""
        if not self.ffmpeg or not path or "://" in path:
            return ""
        out = self._dir / (hashlib.sha1(path.encode()).hexdigest()[:16] + ".jpg")
        if not out.exists():
            r = subprocess.run([self.ffmpeg, "-v", "error", "-i", path, "-an", "-frames:v", "1", "-y", str(out)],
                               capture_output=True, timeout=10)
            if r.returncode != 0 or not out.exists():
                return ""
        return "file://" + str(out)
