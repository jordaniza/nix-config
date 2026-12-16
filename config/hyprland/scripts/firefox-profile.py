import os
import sqlite3
import subprocess
import sys
from contextlib import closing
from pathlib import Path


def find_profile(name):
    root = Path.home() / ".mozilla/firefox"
    matches = set()
    for db in root.glob("Profile Groups/*.sqlite"):
        with closing(sqlite3.connect(db.as_uri() + "?mode=ro", uri=True)) as conn:
            for (path,) in conn.execute("SELECT path FROM Profiles WHERE name = ?", (name,)):
                if (root / path / "prefs.js").is_file():
                    matches.add(root / path)
    if len(matches) != 1:
        raise ValueError(f"Expected one Firefox profile named {name}, found {len(matches)}.")
    return matches.pop()


try:
    profile = find_profile(sys.argv[1])
    os.execlp("firefox", "firefox", "--profile", str(profile))
except (OSError, sqlite3.Error, ValueError) as error:
    sys.exit(subprocess.call(["notify-send", "Firefox profile", str(error)]) or 1)
