"""Copy data/curriculum.json into the Supabase curriculum_items table.

Run once after creating the tables, and again whenever the JSON file changes:
  server/.venv/bin/python server/seed_curriculum.py

Rows with the same code are updated; rows only in Supabase are left alone.
"""

import os
import sys

from envfile import load_env_file

load_env_file()

import lesson_plan  # noqa: E402
from store import Supabase  # noqa: E402


def main() -> None:
    url, key = os.environ.get("SUPABASE_URL"), os.environ.get("SUPABASE_SECRET_KEY")
    if not (url and key):
        sys.exit("Set SUPABASE_URL and SUPABASE_SECRET_KEY in server/.env first.")
    items = lesson_plan.load_curriculum()
    Supabase(url, key).upsert_curriculum(items)
    print(f"Uploaded {len(items)} curriculum skills to Supabase.")


if __name__ == "__main__":
    main()
