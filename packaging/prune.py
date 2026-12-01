"""Remove Qt modules vplay does not use from a PyInstaller bundle (keeps downloads small)."""
import re
import shutil
import sys
from pathlib import Path

DROP = r"(3D|Charts|DataVisualization|Graphs|Location|Positioning|Quick3D|Labs|RemoteObjects|Scxml|Sensors|Test|TextToSpeech|WebChannel|WebSockets|WebView|QmlXmlListModel|Pdf|Designer|Help|Sql|Bluetooth|Nfc|SerialPort)"
root = Path(sys.argv[1])
freed = 0
for pys in root.rglob("PySide6"):
    if not pys.is_dir():
        continue
    for libdir in (pys / "Qt" / "lib", pys):
        if not libdir.exists():
            continue
        for f in libdir.iterdir():
            if f.is_file() and re.match(r"(lib)?Qt6" + DROP, f.name):
                freed += f.stat().st_size
                f.unlink()
    for qml in (pys / "Qt" / "qml", pys / "qml"):
        if not qml.exists():
            continue
        for d in list(qml.iterdir()) + list((qml / "QtQuick").glob("*")) + list((qml / "Qt").glob("*") if (qml / "Qt").exists() else []):
            if d.is_dir() and (re.match(r"Qt" + DROP, d.name) or d.name in ("Quick3D", "Scene2D", "Scene3D", "Qt5Compat", "labs")):
                shutil.rmtree(d, ignore_errors=True)
print("freed MB", round(freed / 1e6))
