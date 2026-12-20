#!/usr/bin/env python3
"""Set Chrome's font families in the last-used profile while Chrome is closed."""

import json
import os
import select
import stat
import tempfile
from pathlib import Path

config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
root = config / "google-chrome"
state = root / "Local State"
if not state.is_file():
    raise SystemExit(0)

# Wait for the profile owner to exit before touching Chrome's Preferences.
while True:
    try:
        lock = os.readlink(root / "SingletonLock")
        pid = int(lock.rsplit("-", 1)[1])
        if Path(f"/proc/{pid}/comm").read_text().strip() != "chrome":
            break
        with os.fdopen(os.pidfd_open(pid), "rb", closefd=True) as process:
            select.select([process], [], [])
    except (FileNotFoundError, ProcessLookupError, IndexError, ValueError):
        break

name = json.loads(state.read_text(encoding="utf-8")).get("profile", {}).get("last_used", "Default")
profile = (root / name).resolve()
target = profile / "Preferences"
if not profile.is_relative_to(root.resolve()) or target.is_symlink() or not target.is_file():
    raise SystemExit(0)

prefs = json.loads(target.read_text(encoding="utf-8"))
fonts = prefs.setdefault("webkit", {}).setdefault("webprefs", {}).setdefault("fonts", {})
before = json.dumps(fonts)
for family in ("standard", "serif", "sansserif", "fixed"):
    fonts.setdefault(family, {})["Zyyy"] = "JetBrains Mono"
for family in ("standard", "serif", "sansserif"):
    fonts[family]["Arab"] = "Vazirmatn NL"
if json.dumps(fonts) == before:
    raise SystemExit(0)

with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=profile, delete=False) as handle:
    temporary = Path(handle.name)
    try:
        json.dump(prefs, handle, ensure_ascii=True, separators=(",", ":"))
        handle.write("\n")
        handle.flush()
        temporary.chmod(stat.S_IMODE(target.stat().st_mode))
        temporary.replace(target)
    finally:
        temporary.unlink(missing_ok=True)
