"""Where the server keeps curriculum skills and generated plans.

With SUPABASE_URL and SUPABASE_SECRET_KEY set, it uses Supabase (through its
REST API, standard library only). Without them, or when Supabase fails, it
falls back to data/curriculum.json and an in-memory cache, so the demo keeps
working offline.

The secret key stays on this server. The app never talks to Supabase.
"""

from __future__ import annotations

import hashlib
import json
import os
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
from collections import OrderedDict
from pathlib import Path
from typing import Callable

import lesson_plan

CACHE_SIZE = 200
CURRICULUM_TTL = 300  # seconds; Kyra's edits show up within 5 minutes
TIMEOUT = 5

# fetch(method, url, headers, body) -> (status, response bytes)
Fetch = Callable[[str, str, dict, bytes | None], tuple[int, bytes]]


def http_fetch(method: str, url: str, headers: dict, body: bytes | None) -> tuple[int, bytes]:
    req = urllib.request.Request(url, data=body, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=TIMEOUT) as r:
            return r.status, r.read()
    except urllib.error.HTTPError as e:
        return e.code, e.read()


def db_key(key: str) -> str:
    """A short, URL-safe id for a cache key (which is JSON with quotes and commas)."""
    return hashlib.sha256(key.encode()).hexdigest()


class Supabase:
    def __init__(self, url: str, key: str, fetch: Fetch = http_fetch):
        self.base = url.rstrip("/") + "/rest/v1"
        self.fetch = fetch
        self.headers = {"apikey": key, "Content-Type": "application/json"}
        if key.startswith("eyJ"):  # older JWT-style service_role key
            self.headers["Authorization"] = f"Bearer {key}"

    def _call(self, method: str, path: str, body=None, prefer: str | None = None):
        headers = dict(self.headers)
        if prefer:
            headers["Prefer"] = prefer
        data = json.dumps(body, ensure_ascii=False).encode() if body is not None else None
        status, raw = self.fetch(method, self.base + path, headers, data)
        if status >= 300:
            raise RuntimeError(f"Supabase {method} {path.split('?')[0]} -> {status}: {raw[:200]!r}")
        return json.loads(raw) if raw else None

    def curriculum(self) -> list[dict]:
        rows = self._call("GET", "/curriculum_items?select=*")
        return [{k: r[k] for k in ("code", "source", "subject", "grade", "text",
                                   "keywords", "url", "year", "verified")} for r in rows]

    def upsert_curriculum(self, items: list[dict]) -> None:
        self._call("POST", "/curriculum_items", items, prefer="resolution=merge-duplicates")

    def get_plan(self, key: str) -> dict | None:
        rows = self._call("GET", "/plan_cache?select=plan&cache_key=eq." + urllib.parse.quote(key, safe=""))
        return rows[0]["plan"] if rows else None

    def put_plan(self, key: str, plan: dict, model: str) -> None:
        self._call("POST", "/plan_cache", {"cache_key": key, "plan": plan, "model": model},
                   prefer="resolution=merge-duplicates")


class Store:
    """Curriculum and plan cache, Supabase first, local fallback always."""

    def __init__(self, supabase: Supabase | None = None, local_file: Path = lesson_plan.DATA_FILE):
        self.db, self.local_file = supabase, local_file
        self.lock = threading.Lock()
        self.memory: OrderedDict[str, dict] = OrderedDict()
        self._curriculum: list[dict] | None = None
        self._loaded_at = 0.0
        self.source = "json"

    @staticmethod
    def from_env(fetch: Fetch = http_fetch) -> "Store":
        url, key = os.environ.get("SUPABASE_URL"), os.environ.get("SUPABASE_SECRET_KEY")
        return Store(Supabase(url, key, fetch) if url and key else None)

    def _warn(self, what: str, e: Exception) -> None:
        print(f"Supabase unavailable ({what}), using local data: {e}")

    def curriculum(self) -> list[dict]:
        with self.lock:
            fresh = self._curriculum is not None and time.time() - self._loaded_at < CURRICULUM_TTL
            if fresh:
                return self._curriculum
        items, source = None, "json"
        if self.db:
            try:
                items, source = self.db.curriculum(), "supabase"
                if not items:  # an empty table is a mistake, not "no skills"
                    items, source = None, "json"
            except Exception as e:
                self._warn("curriculum", e)
        if items is None:
            items = lesson_plan.load_curriculum(self.local_file)
        with self.lock:
            self._curriculum, self._loaded_at, self.source = items, time.time(), source
        return items

    def get_plan(self, key: str) -> dict | None:
        with self.lock:
            if key in self.memory:
                self.memory.move_to_end(key)
                return self.memory[key]
        if self.db:
            try:
                plan = self.db.get_plan(db_key(key))
                if plan is not None:
                    self._remember(key, plan)
                return plan
            except Exception as e:
                self._warn("cache read", e)
        return None

    def put_plan(self, key: str, plan: dict, model: str) -> None:
        self._remember(key, plan)
        if self.db:
            try:
                self.db.put_plan(db_key(key), plan, model)
            except Exception as e:
                self._warn("cache write", e)

    def _remember(self, key: str, plan: dict) -> None:
        with self.lock:
            self.memory[key] = plan
            while len(self.memory) > CACHE_SIZE:
                self.memory.popitem(last=False)
