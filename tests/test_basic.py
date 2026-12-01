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
