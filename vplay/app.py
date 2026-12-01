"""QML application object: window actions, flyout state, icon lookup, file dialog."""
from pathlib import Path

from PySide6.QtCore import Property, QObject, QUrl, Signal, Slot
from PySide6.QtWidgets import QFileDialog

ICONS = Path(__file__).parent / "assets" / "icons"


class App(QObject):
    windowAction = Signal(str)
    flyoutChanged = Signal()
    sidebarChanged = Signal()

    def __init__(self, player, parent=None):
        super().__init__(parent)
        self._player = player
        self._flyout = ""
        self._sidebar = False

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
            self.sidebarChanged.emit()

    sidebar = Property(bool, _get_sidebar, _set_sidebar, notify=sidebarChanged)
