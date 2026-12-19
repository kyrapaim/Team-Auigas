"""Load server/.env (git-ignored) before any setting is read."""

import os
from pathlib import Path


def load_env_file(path: Path = Path(__file__).parent / ".env") -> None:
    """Read KEY=value lines from server/.env (git-ignored). Real env vars win."""
    if not path.exists():
        return
    for line in path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if line and not line.startswith("#") and "=" in line:
            key, value = line.split("=", 1)
            os.environ.setdefault(key.strip(), value.strip().strip('"').strip("'"))
