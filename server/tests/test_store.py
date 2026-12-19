"""Supabase layer, tested against a fake REST API: no network."""

import json
import sys
import urllib.parse
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import store  # noqa: E402
from store import Store, Supabase  # noqa: E402

ROW = {"code": "EF07MA02", "source": "BNCC", "subject": "matematica", "grade": 7,
       "text": "Resolver problemas com porcentagens.", "keywords": ["porcentagens"],
       "url": "https://basenacionalcomum.mec.gov.br/", "year": 2017, "verified": True,
       "updated_at": "2026-12-19T10:00:00Z"}


class FakeSupabase:
    """Just enough of Supabase's REST API (PostgREST) for these tables."""

    def __init__(self, curriculum=None, down=False):
        self.tables = {"curriculum_items": list(curriculum or []), "plan_cache": []}
        self.down, self.requests = down, []

    def __call__(self, method, url, headers, body):
        self.requests.append((method, url, headers, body))
        if self.down:
            raise OSError("connection refused")
        path, _, query = url.partition("?")
        table = path.rsplit("/", 1)[1]
        if method == "GET":
            rows = self.tables[table]
            for part in query.split("&"):
                col, _, cond = part.partition("=")
                if cond.startswith("eq."):
                    want = urllib.parse.unquote(cond[3:])
                    rows = [r for r in rows if r[col] == want]
            return 200, json.dumps(rows).encode()
        if method == "POST":
            assert headers["Prefer"] == "resolution=merge-duplicates"
            new = json.loads(body)
            new = new if isinstance(new, list) else [new]
            pk = "code" if table == "curriculum_items" else "cache_key"
            keep = [r for r in self.tables[table] if r[pk] not in {n[pk] for n in new}]
            self.tables[table] = keep + new
            return 201, b""
        return 405, b""


def make(fake, key="sb_secret_abc"):
    return Store(Supabase("https://x.supabase.co", key, fake))


def test_curriculum_comes_from_supabase():
    s = make(FakeSupabase([ROW]))
    items = s.curriculum()
    assert s.source == "supabase" and items[0]["code"] == "EF07MA02"
    assert "updated_at" not in items[0]


def test_curriculum_falls_back_to_json_when_supabase_is_down_or_empty():
    for fake in (FakeSupabase(down=True), FakeSupabase([])):
        s = make(fake)
        assert s.curriculum() and s.source == "json"


def test_curriculum_is_reread_after_the_ttl(monkeypatch):
    fake = FakeSupabase([ROW])
    s = make(fake)
    s.curriculum()
    s.curriculum()
    assert len(fake.requests) == 1
    monkeypatch.setattr(store, "CURRICULUM_TTL", 0)
    s.curriculum()
    assert len(fake.requests) == 2


def test_plans_are_cached_in_supabase_across_restarts():
    fake = FakeSupabase([ROW])
    key = json.dumps(["porcentagens", 7, 15, "parent", "pt", ""])
    make(fake).put_plan(key, {"title": "Desconto"}, "claude-opus-5-5")
    saved = fake.tables["plan_cache"][0]
    assert saved["cache_key"] == store.db_key(key) and saved["model"] == "claude-opus-5-5"
    fresh = make(fake)  # a restarted server: empty memory
    assert fresh.get_plan(key) == {"title": "Desconto"}


def test_cache_still_works_in_memory_when_supabase_is_down():
    s = make(FakeSupabase(down=True))
    s.put_plan("k", {"title": "x"}, "m")
    assert s.get_plan("k") == {"title": "x"}
    assert s.get_plan("other") is None


def test_key_headers():
    fake = FakeSupabase([ROW])
    make(fake, "sb_secret_abc").curriculum()
    assert fake.requests[-1][2]["apikey"] == "sb_secret_abc"
    assert "Authorization" not in fake.requests[-1][2]
    make(fake, "eyJhbGciOi.legacy").curriculum()
    assert fake.requests[-1][2]["Authorization"] == "Bearer eyJhbGciOi.legacy"


def test_no_supabase_settings_means_local_only(monkeypatch):
    monkeypatch.delenv("SUPABASE_URL", raising=False)
    monkeypatch.delenv("SUPABASE_SECRET_KEY", raising=False)
    s = Store.from_env()
    assert s.db is None and s.curriculum() and s.source == "json"
