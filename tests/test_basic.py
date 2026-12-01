import os
import subprocess
import sys

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")


def test_tokens():
    from vplay.tokens import load_tokens
    t = load_tokens()
    assert t["Accent_Main"] == "#D37918"
    assert t["BG_B2"].startswith("#")


def test_icons_present():
    from vplay.app import ICONS
    for n in ["play", "pause", "previous", "next", "volume-high", "subtitles", "settings", "queue"]:
        assert (ICONS / f"{n}.svg").exists()


def test_selftest_runs():
    r = subprocess.run([sys.executable, "-m", "vplay", "--selftest", "--backend", "qt"],
                       capture_output=True, text=True, timeout=60)
    assert r.returncode == 0, r.stderr
    assert "ui=ok" in r.stdout


def test_playback_advances(tmp_path):
    import shutil
    import time
    ff = shutil.which("ffmpeg")
    if not ff:
        import pytest
        pytest.skip("no ffmpeg")
    clip = tmp_path / "c.mp4"
    subprocess.run([ff, "-v", "error", "-f", "lavfi", "-i", "testsrc=size=320x180:rate=15", "-t", "4",
                    "-pix_fmt", "yuv420p", "-y", str(clip)], check=True)
    from PySide6.QtWidgets import QApplication
    from vplay.backend import QtBackend
    app = QApplication.instance() or QApplication([])
    p = QtBackend()
    p.open(str(clip))
    t0 = time.time()
    while time.time() - t0 < 6 and p._position() < 500:
        app.processEvents()
        time.sleep(0.02)
    assert p._duration() > 3000
    assert p._position() >= 500
    p.seek(2500)
    for _ in range(50):
        app.processEvents()
        time.sleep(0.02)
    assert p._position() >= 2400
    assert p.queueItems()[0]["current"] is True


def test_stream_bookmarks(tmp_path, monkeypatch):
    monkeypatch.setenv("XDG_CONFIG_HOME", str(tmp_path))
    from PySide6.QtWidgets import QApplication
    QApplication.instance() or QApplication([])
    from vplay.library import Library
    lib = Library()
    lib._file = tmp_path / "streams.json"
    lib.addStream("Radio", "https://example.org/live.mp3")
    lib.addStream("bad", "not a url")
    assert [s["name"] for s in lib.streams()] == ["Radio"]
    lib.removeStream(0)
    assert lib.streams() == []


def test_audio_detection():
    from vplay.library import is_audio
    assert is_audio("a.FLAC") and not is_audio("a.mkv")
