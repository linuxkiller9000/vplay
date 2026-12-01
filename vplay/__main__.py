import argparse
import os
import sys
from pathlib import Path

from PySide6.QtCore import QObject, QUrl
from PySide6 import QtQuick  # noqa: F401
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtWidgets import QApplication

from . import __version__
from .app import App
from .backend import make_backend
from .library import Library
from .thumbs import Thumbnailer
from .tokens import load_tokens


def _quit_now():
    sys.stdout.flush()
    sys.stderr.flush()
    os._exit(0)


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(prog="vplay", description="vplay media player")
    ap.add_argument("files", nargs="*")
    ap.add_argument("--backend", choices=["auto", "vlc", "qt"], default="auto")
    ap.add_argument("--version", action="version", version=f"vplay {__version__}")
    ap.add_argument("--selftest", action="store_true", help="load the UI and exit 0 (for CI)")
    ap.add_argument("--show", choices=["sidebar", "audio", "subtitles", "library", "hotkeys", "settings", "welcome"], help="open a panel (for screenshots)")
    ap.add_argument("--report", metavar="FILE", help="with --selftest, also write the result line to FILE")
    ap.add_argument("--screenshot", metavar="PNG", help="render the window to a PNG and quit")
    args = ap.parse_args(argv)

    def mark(msg):
        if args.report:
            with open(args.report, "a") as fh:
                fh.write(msg + "\n")

    mark("start")
    qt_app = QApplication(sys.argv[:1])
    mark("qapp")
    qt_app.setApplicationName("vplay")
    if args.selftest or args.screenshot:
        os.environ.setdefault("XDG_CONFIG_HOME", "/tmp/vplay-test-config")
    player = make_backend(args.backend)
    mark("backend")
    app = App(player)
    thumbs = Thumbnailer()
    lib = Library()
    tokens = {k: v for k, v in load_tokens().items()}

    engine = QQmlApplicationEngine()
    ctx = engine.rootContext()
    ctx.setContextProperty("Player", player)
    ctx.setContextProperty("Ui", app)
    ctx.setContextProperty("Thumbs", thumbs)
    ctx.setContextProperty("Lib", lib)
    ctx.setContextProperty("T", tokens)
    engine.load(QUrl.fromLocalFile(str(Path(__file__).parent / "qml" / "Main.qml")))
    if not engine.rootObjects():
        print("vplay: failed to load the interface", file=sys.stderr)
        return 1
    mark("qml loaded")
    root = engine.rootObjects()[0]
    vo = root.findChild(QObject, "video")
    if vo is not None:
        player.attach_sink(vo.property("videoSink"))
    if args.show == "sidebar":
        app.sidebar = True
    elif args.show in ("hotkeys", "settings", "welcome"):
        app.overlay = args.show
    elif args.show == "library":
        app.library = True
    elif args.show:
        app.flyout = args.show
    for f in args.files:
        player.open(f)

    from PySide6.QtCore import QTimer
    if args.screenshot:
        def shot():
            root.grabWindow().save(args.screenshot)
            sys.stdout.flush()
            os._exit(0)
        QTimer.singleShot(1500, shot)
    elif args.selftest:
        from .thumbs import find_ffmpeg
        line = (f"vplay {__version__} backend={type(player).__name__} ui=ok "
                f"frozen={bool(getattr(sys, 'frozen', False))} ffmpeg={find_ffmpeg()}")
        print(line)
        if args.report:
            mark(line)
        QTimer.singleShot(300, lambda: (mark("event loop ran, exiting"), _quit_now()))  # quit() can hang on some Windows setups
    rc = qt_app.exec()
    del root, vo
    engine.deleteLater()
    qt_app.processEvents()
    del engine
    sys.stdout.flush()
    os._exit(rc)  # skip teardown ordering warnings from QML bindings


if __name__ == "__main__":
    raise SystemExit(main())
