"""Playback backends. libVLC is the main engine; QtMultimedia (ffmpeg) is the fallback."""
from __future__ import annotations

import ctypes
import os
from pathlib import Path

from PySide6.QtCore import Property, QObject, QUrl, Signal, Slot
from PySide6.QtMultimedia import QAudioOutput, QMediaPlayer, QVideoSink


def vlc_available() -> bool:
    try:
        import vlc  # noqa: F401
        vlc.Instance("--quiet").release()
        return True
    except Exception:
        return False


class PlayerBase(QObject):
    """Common interface seen by QML. Times are in milliseconds, volume is 0..100."""

    positionChanged = Signal()
    durationChanged = Signal()
    playingChanged = Signal()
    volumeChanged = Signal()
    sourceChanged = Signal()
    videoSinkChanged = Signal()
    errorOccurred = Signal(str)

    def __init__(self, parent=None):
        super().__init__(parent)
        self._sink = QVideoSink(self)
        self._queue: list[str] = []
        self._index = -1

    # --- queue helpers shared by all backends
    @Slot(str)
    def open(self, path: str):
        path = path.replace("file://", "") if path.startswith("file://") else path
        if path not in self._queue:
            self._queue.append(path)
            self.queueChanged.emit()
        self._index = self._queue.index(path)
        self._load(path)
        self.play()

    queueChanged = Signal()

    @Slot(str)
    def openUrl(self, url: str):
        """Play a network stream (http, https, rtsp, ...). Added to the queue as-is."""
        if url not in self._queue:
            self._queue.append(url)
            self.queueChanged.emit()
        self._index = self._queue.index(url)
        self._load(url)
        self.play()

    @Slot(result="QVariantList")
    def queueItems(self):
        return [{"index": i, "name": (Path(q).name if "://" not in q else q), "current": i == self._index}
                for i, q in enumerate(self._queue)]

    @Slot(int)
    def playIndex(self, i: int):
        if 0 <= i < len(self._queue):
            self._index = i
            self._load(self._queue[i])
            self.play()

    @Slot(int)
    def removeAt(self, i: int):
        if 0 <= i < len(self._queue) and i != self._index:
            del self._queue[i]
            if i < self._index:
                self._index -= 1
            self.queueChanged.emit()

    @Slot()
    def next(self):
        if self._index + 1 < len(self._queue):
            self._index += 1
            self._load(self._queue[self._index])
            self.play()

    @Slot()
    def previous(self):
        if self._position() > 3000 or self._index <= 0:
            self.seek(0)
        else:
            self._index -= 1
            self._load(self._queue[self._index])
            self.play()

    @Slot()
    def toggle(self):
        self.pause() if self._playing() else self.play()

    def attach_sink(self, sink):
        """Route video frames to the QML VideoOutput sink."""
        self._sink = sink
        self._attach(sink)

    def _attach(self, sink): ...

    # tracks: lists of {"id": int, "name": str}; -1 id means off
    @Slot(result="QVariantList")
    def audioTracks(self): return []

    @Slot(result="QVariantList")
    def subtitleTracks(self): return []

    @Slot(int)
    def setAudioTrack(self, tid): ...

    @Slot(int)
    def setSubtitleTrack(self, tid): ...

    @Slot(str)
    def loadSubtitle(self, path): ...

    @Slot(float)
    def setSpeed(self, rate): ...

    def _position(self): return 0
    def _duration(self): return 0
    def _playing(self): return False
    def _volume(self): return 0

    position = Property(int, lambda s: s._position(), notify=positionChanged)
    duration = Property(int, lambda s: s._duration(), notify=durationChanged)
    playing = Property(bool, lambda s: s._playing(), notify=playingChanged)
    volume = Property(int, lambda s: s._volume(), notify=volumeChanged)

    @Property(str, notify=sourceChanged)
    def title(self):
        return Path(self._queue[self._index]).name if self._index >= 0 else ""

    @Property(int, notify=sourceChanged)
    def queueLength(self):
        return len(self._queue)

    @Property(str, notify=sourceChanged)
    def currentPath(self):
        return self._queue[self._index] if self._index >= 0 else ""

    # to implement

    def _load(self, path: str): ...
    @Slot()
    def play(self): ...
    @Slot()
    def pause(self): ...
    @Slot(int)
    def seek(self, ms: int): ...
    @Slot(int)
    def setVolume(self, v: int): ...


class QtBackend(PlayerBase):
    """QtMultimedia (ffmpeg backend). Used when libVLC is missing."""

    def __init__(self, parent=None):
        super().__init__(parent)
        self._audio = QAudioOutput(self)
        self._player = QMediaPlayer(self)
        self._player.setAudioOutput(self._audio)
        self._player.positionChanged.connect(lambda *_: self.positionChanged.emit())
        self._player.durationChanged.connect(lambda *_: self.durationChanged.emit())
        self._player.playbackStateChanged.connect(lambda *_: self.playingChanged.emit())
        self._player.errorOccurred.connect(lambda e, msg: self.errorOccurred.emit(msg))
        self._player.mediaStatusChanged.connect(self._status)
        self._audio.setVolume(0.8)

    def _attach(self, sink):
        self._player.setVideoSink(sink)

    def _status(self, st):
        if st == QMediaPlayer.MediaStatus.EndOfMedia:
            self.next()

    def _load(self, path):
        self._player.setSource(QUrl.fromLocalFile(os.path.abspath(path)))
        self.sourceChanged.emit()

    def _position(self):
        return int(self._player.position())

    def _duration(self):
        return int(self._player.duration())

    def _playing(self):
        return self._player.playbackState() == QMediaPlayer.PlaybackState.PlayingState

    def _volume(self):
        return round(self._audio.volume() * 100)

    @Slot(result="QVariantList")
    def audioTracks(self):
        return [{"id": i, "name": self._tname(t, i)} for i, t in enumerate(self._player.audioTracks())]

    @Slot(result="QVariantList")
    def subtitleTracks(self):
        return [{"id": -1, "name": "Off"}] + [
            {"id": i, "name": self._tname(t, i)} for i, t in enumerate(self._player.subtitleTracks())]

    @staticmethod
    def _tname(meta, i):
        from PySide6.QtMultimedia import QMediaMetaData
        lang = meta.value(QMediaMetaData.Key.Language)
        title = meta.stringValue(QMediaMetaData.Key.Title) if hasattr(meta, "stringValue") else ""
        label = title or (lang.name if hasattr(lang, "name") else "") or ""
        return f"Track {i + 1}" + (f" ({label})" if label else "")

    @Slot(int)
    def setAudioTrack(self, tid):
        self._player.setActiveAudioTrack(tid)

    @Slot(int)
    def setSubtitleTrack(self, tid):
        self._player.setActiveSubtitleTrack(tid)

    @Slot(float)
    def setSpeed(self, rate):
        self._player.setPlaybackRate(rate)

    @Slot()
    def play(self):
        self._player.play()

    @Slot()
    def pause(self):
        self._player.pause()

    @Slot(int)
    def seek(self, ms):
        self._player.setPosition(max(0, int(ms)))

    @Slot(int)
    def setVolume(self, v):
        self._audio.setVolume(max(0, min(100, v)) / 100)
        self.volumeChanged.emit()


class VlcBackend(PlayerBase):
    """libVLC engine. Frames are delivered with video callbacks into a QVideoSink,
    which works on Wayland (no native window embedding needed)."""

    def __init__(self, parent=None):
        super().__init__(parent)
        import vlc
        self._vlc = vlc
        self._inst = vlc.Instance("--quiet", "--no-xlib")
        self._mp = self._inst.media_player_new()
        self._w = self._h = 0
        self._buf = None
        self._frame_ptr = None
        self._setup_callbacks()
        self._vol = 80
        self._mp.audio_set_volume(self._vol)
        ev = self._mp.event_manager()
        ev.event_attach(vlc.EventType.MediaPlayerEndReached, lambda e: self.next())
        from PySide6.QtCore import QTimer
        self._timer = QTimer(self)
        self._timer.setInterval(100)
        self._timer.timeout.connect(self._tick)
        self._timer.start()
        self._last = (0, 0, False)

    def _setup_callbacks(self):
        vlc = self._vlc
        LOCK = ctypes.CFUNCTYPE(ctypes.c_void_p, ctypes.c_void_p, ctypes.POINTER(ctypes.c_void_p))
        UNLOCK = ctypes.CFUNCTYPE(None, ctypes.c_void_p, ctypes.c_void_p, ctypes.POINTER(ctypes.c_void_p))
        DISPLAY = ctypes.CFUNCTYPE(None, ctypes.c_void_p, ctypes.c_void_p)
        FORMAT = ctypes.CFUNCTYPE(ctypes.c_uint, ctypes.POINTER(ctypes.c_void_p),
                                  ctypes.c_char_p, ctypes.POINTER(ctypes.c_uint),
                                  ctypes.POINTER(ctypes.c_uint), ctypes.POINTER(ctypes.c_uint),
                                  ctypes.POINTER(ctypes.c_uint))

        def fmt(opaque, chroma, w, h, pitches, lines):
            chroma_str = b"RV32"
            ctypes.memmove(chroma, chroma_str, 4)
            self._w, self._h = w[0], h[0]
            pitches[0] = self._w * 4
            lines[0] = self._h
            size = self._w * self._h * 4
            self._buf = (ctypes.c_ubyte * size)()
            return 1

        def lock(opaque, planes):
            planes[0] = ctypes.cast(self._buf, ctypes.c_void_p)
            return None

        def unlock(opaque, pic, planes):
            pass

        def display(opaque, pic):
            from PySide6.QtGui import QImage
            from PySide6.QtMultimedia import QVideoFrame
            img = QImage(bytes(self._buf), self._w, self._h, self._w * 4,
                         QImage.Format.Format_RGB32)
            self._sink.setVideoFrame(QVideoFrame(img))

        self._cb = (FORMAT(fmt), LOCK(lock), UNLOCK(unlock), DISPLAY(display))
        vlc.libvlc_video_set_format_callbacks(self._mp, self._cb[0], None)
        vlc.libvlc_video_set_callbacks(self._mp, self._cb[1], self._cb[2], self._cb[3], None)

    def _tick(self):
        cur = (self._position(), self._duration(), self._playing())
        if cur[0] != self._last[0]:
            self.positionChanged.emit()
        if cur[1] != self._last[1]:
            self.durationChanged.emit()
        if cur[2] != self._last[2]:
            self.playingChanged.emit()
        self._last = cur

    def _load(self, path):
        self._mp.set_media(self._inst.media_new_path(os.path.abspath(path)))
        self.sourceChanged.emit()

    def _position(self):
        return max(0, self._mp.get_time())

    def _duration(self):
        return max(0, self._mp.get_length())

    def _playing(self):
        return bool(self._mp.is_playing())

    def _volume(self):
        return self._vol

    @Slot(result="QVariantList")
    def audioTracks(self):
        return [{"id": t[0], "name": t[1].decode(errors="replace") if isinstance(t[1], bytes) else str(t[1])}
                for t in (self._mp.audio_get_track_description() or [])]

    @Slot(result="QVariantList")
    def subtitleTracks(self):
        return [{"id": t[0], "name": t[1].decode(errors="replace") if isinstance(t[1], bytes) else str(t[1])}
                for t in (self._mp.video_get_spu_description() or [])]

    @Slot(int)
    def setAudioTrack(self, tid):
        self._mp.audio_set_track(tid)

    @Slot(int)
    def setSubtitleTrack(self, tid):
        self._mp.video_set_spu(tid)

    @Slot(str)
    def loadSubtitle(self, path):
        self._mp.add_slave(self._vlc.MediaSlaveType.subtitle, "file://" + os.path.abspath(path), True)

    @Slot(float)
    def setSpeed(self, rate):
        self._mp.set_rate(rate)

    @Slot()
    def play(self):
        self._mp.play()

    @Slot()
    def pause(self):
        self._mp.set_pause(1)

    @Slot(int)
    def seek(self, ms):
        self._mp.set_time(max(0, int(ms)))

    @Slot(int)
    def setVolume(self, v):
        self._vol = max(0, min(125, v))
        self._mp.audio_set_volume(self._vol)
        self.volumeChanged.emit()


def make_backend(prefer: str = "auto", parent=None) -> PlayerBase:
    if prefer in ("auto", "vlc") and vlc_available():
        return VlcBackend(parent)
    if prefer == "vlc":
        raise RuntimeError("libVLC not found: install vlc (pacman -S vlc)")
    return QtBackend(parent)
