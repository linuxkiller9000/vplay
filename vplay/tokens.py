"""Design tokens loaded from the Figma paint styles (Dark theme)."""
import json
from pathlib import Path

ASSETS = Path(__file__).parent / "assets"


def load_tokens(theme: str = "Dark") -> dict:
    data = json.loads((ASSETS / "tokens.json").read_text())
    out = {}
    for p in data["paintStyles"]:
        name = p["name"]
        if not name.startswith(theme + "/"):
            continue
        key = name[len(theme) + 1:].replace("/", "_").replace(" ", "")
        out[key] = p["hex"]
    return out
