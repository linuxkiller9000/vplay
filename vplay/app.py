"""QML application object: window actions, flyout state, icon lookup, file dialog."""
from pathlib import Path

from PySide6.QtCore import Property, QObject, QSettings, QUrl, Signal, Slot
from PySide6.QtWidgets import QFileDialog

ICONS = Path(__file__).parent / "assets" / "icons"


class App(QObject):
    windowAction = Signal(str)
    flyoutChanged = Signal()
    sidebarChanged = Signal()
    libraryChanged = Signal()
    overlayChanged = Signal()
    settingsChanged = Signal()

    def __init__(self, player, parent=None):
        super().__init__(parent)
        self._player = player
        self._flyout = ""
        self._sidebar = False
        self._library = False
        self._overlay = ""
        self._qs = QSettings("vplay", "vplay")
        self._auto_hide = self._qs.value("autoHide", True, type=bool)
        self._def_vol = int(self._qs.value("defaultVolume", 80))
        self._seen = self._qs.value("seenWelcome", False, type=bool)
        self.backendName = type(player).__name__.replace("Backend", "").replace("Vlc", "libVLC").replace("Qt", "Qt/ffmpeg")
        player.setVolume(self._def_vol)

    @Slot(str, result=str)
    def iconUrl(self, name: str) -> str:
        return QUrl.fromLocalFile(str(ICONS / f"{name}.svg")).toString()

    @Slot()
    def toggleFullscreen(self):
        self.windowAction.emit("fullscreen")

    @Slot()
    def toggleMaximize(self):
        self.windowAction.emit("maximize")

    @Slot()
    def minimize(self):
        self.windowAction.emit("minimize")

    @Slot()
    def openDialog(self):
        path, _ = QFileDialog.getOpenFileName(None, "Open media", "", "Media (*)")
        if path:
            self._player.open(path)

    @Slot()
    def openSubtitleDialog(self):
        path, _ = QFileDialog.getOpenFileName(None, "Load subtitles", "", "Subtitles (*.srt *.ass *.ssa *.vtt *.sub)")
        if path:
            self._player.loadSubtitle(path)

    def _get_flyout(self):
        return self._flyout

    def _set_flyout(self, v):
        if v != self._flyout:
            self._flyout = v
            self.flyoutChanged.emit()

    flyout = Property(str, _get_flyout, _set_flyout, notify=flyoutChanged)

    def _get_sidebar(self):
        return self._sidebar

    def _set_sidebar(self, v):
        if v != self._sidebar:
            self._sidebar = v
            if v and self._library:
                self._library = False
                self.libraryChanged.emit()
            self.sidebarChanged.emit()

    sidebar = Property(bool, _get_sidebar, _set_sidebar, notify=sidebarChanged)

    def _get_library(self):
        return self._library

    def _set_library(self, v):
        if v != self._library:
            self._library = v
            if v:
                self.sidebar = False
            self.libraryChanged.emit()

    library = Property(bool, _get_library, _set_library, notify=libraryChanged)

    def _get_overlay(self):
        return self._overlay

    def _set_overlay(self, v):
        if v != self._overlay:
            self._overlay = v
            self.overlayChanged.emit()

    overlay = Property(str, _get_overlay, _set_overlay, notify=overlayChanged)

    @Property(str, constant=True)
    def backendLabel(self):
        return self.backendName

    def _get_auto_hide(self):
        return self._auto_hide

    def _set_auto_hide(self, v):
        self._auto_hide = bool(v)
        self._qs.setValue("autoHide", self._auto_hide)
        self.settingsChanged.emit()

    autoHide = Property(bool, _get_auto_hide, _set_auto_hide, notify=settingsChanged)

    def _get_def_vol(self):
        return self._def_vol

    def _set_def_vol(self, v):
        self._def_vol = max(0, min(125, int(v)))
        self._qs.setValue("defaultVolume", self._def_vol)
        self._player.setVolume(self._def_vol)
        self.settingsChanged.emit()

    defaultVolume = Property(int, _get_def_vol, _set_def_vol, notify=settingsChanged)

    def _get_seen(self):
        return self._seen

    def _set_seen(self, v):
        self._seen = bool(v)
        self._qs.setValue("seenWelcome", self._seen)

    seenWelcome = Property(bool, _get_seen, _set_seen, notify=settingsChanged)

    @Slot()
    def togglePip(self):
        self.windowAction.emit("pip")
