#!/usr/bin/env python3
"""Set the Western and Arabic-script fonts in Firefox's default local profiles."""

import configparser
import os
from pathlib import Path

home = Path.home()
config_home = Path(os.environ.get("XDG_CONFIG_HOME") or home / ".config")
profile_roots = (config_home / "mozilla/firefox", home / ".mozilla/firefox")
start = "// BEGIN chezmoi Persian font"
end = "// END chezmoi Persian font"
font_prefs = f"""{start}
user_pref("font.default.x-western", "sans-serif");
user_pref("font.name.sans-serif.x-western", "JetBrains Mono");
user_pref("font.name.serif.x-western", "JetBrains Mono");
user_pref("font.name.monospace.x-western", "JetBrains Mono");
user_pref("font.name.serif.ar", "Vazirmatn NL");
user_pref("font.name.sans-serif.ar", "Vazirmatn NL");
{end}
"""

for root in profile_roots:
    profiles = configparser.ConfigParser(interpolation=None)
    if not profiles.read(root / "profiles.ini", encoding="utf-8"):
        continue

    defaults = {
        profile["Default"]
        for profile in profiles.values()
        if profile.name.startswith("Install") and profile.get("Default")
    }
    if not defaults:
        defaults = {
            profile["Path"]
            for profile in profiles.values()
            if profile.name.startswith("Profile")
            and profile.get("Default") == "1"
            and profile.get("Path")
        }

    for name in defaults:
        profile = (root / name).resolve()
        if not profile.is_relative_to(root.resolve()) or not profile.is_dir():
            continue
        target = profile / "user.js"
        if target.is_symlink():
            continue

        original = target.read_text(encoding="utf-8") if target.is_file() else ""
        before, marker, after = original.partition(start)
        if marker:
            _, end_marker, after = after.partition(end)
            if not end_marker:
                continue
            content = before + font_prefs.rstrip("\n") + after
        else:
            separator = "" if not original or original.endswith("\n") else "\n"
            content = original + separator + font_prefs
        if content != original:
            target.write_text(content, encoding="utf-8")
