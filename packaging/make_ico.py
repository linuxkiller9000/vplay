"""Render packaging/vplay.svg to packaging/vplay.ico (used by the Windows installer build)."""
import sys
from pathlib import Path

from PySide6.QtCore import QBuffer, QByteArray, Qt
from PySide6.QtGui import QGuiApplication, QImage, QPainter
from PySide6.QtSvg import QSvgRenderer
from PIL import Image
import io

here = Path(__file__).parent
app = QGuiApplication(sys.argv[:1])
r = QSvgRenderer(str(here / "vplay.svg"))
img = QImage(256, 256, QImage.Format_ARGB32)
img.fill(Qt.transparent)
p = QPainter(img)
r.render(p)
p.end()
ba = QByteArray()
buf = QBuffer(ba)
buf.open(QBuffer.WriteOnly)
img.save(buf, "PNG")
Image.open(io.BytesIO(bytes(ba))).save(here / "vplay.ico", sizes=[(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
print("wrote", here / "vplay.ico")
