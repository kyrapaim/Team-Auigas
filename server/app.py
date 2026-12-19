"""Small HTTP server for the lesson-plan tool. Standard library only, plus the
Anthropic SDK used in lesson_plan.py.

Run:  server/.venv/bin/python server/app.py [--host 0.0.0.0] [--port 8787]

Endpoints:
  GET  /health        -> {"ok": true, "model": ...}
  POST /lesson-plan   -> a checked plan, or {"error": code, "message": ...}

Credentials: the Anthropic client reads them from the environment
(ANTHROPIC_API_KEY, or an `ant auth login` profile). They never go to the app.
"""

from __future__ import annotations

import argparse
import json
import os
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

import anthropic

from envfile import load_env_file

load_env_file()  # before lesson_plan and store read their settings

import lesson_plan  # noqa: E402
from store import Store  # noqa: E402

NOT_COVERED_TTL = 600  # seconds
DAILY_LIMIT = int(os.environ.get("LESSON_DAILY_LIMIT", "20"))  # plans per device per day
ALLOWED_ORIGIN = os.environ.get("LESSON_ALLOWED_ORIGIN", "*")  # set to the web app's address when hosted


class State:
    def __init__(self, client, store: Store):
        self.client, self.store = client, store
        self.lock = threading.Lock()
        self.usage: dict[tuple[str, str], int] = {}
        # Topics Claude found no skill for, so asking again doesn't pay again.
        # Memory only, and short, so skills Kyra adds are picked up soon.
        self.not_covered: dict[str, float] = {}

    def known_not_covered(self, key: str) -> bool:
        with self.lock:
            t = self.not_covered.get(key)
            return t is not None and time.time() - t < NOT_COVERED_TTL

    def remember_not_covered(self, key: str) -> None:
        with self.lock:
            now = time.time()
            self.not_covered = {k: t for k, t in self.not_covered.items() if now - t < NOT_COVERED_TTL}
            self.not_covered[key] = now

    def take_quota(self, device: str) -> bool:
        day = time.strftime("%Y-%m-%d")
        with self.lock:
            # Forget earlier days so this never grows without limit.
            self.usage = {k: v for k, v in self.usage.items() if k[1] == day}
            n = self.usage.get((device, day), 0)
            if n >= DAILY_LIMIT:
                return False
            self.usage[(device, day)] = n + 1
            return True


NOT_COVERED_MESSAGE = "This topic doesn't match the curriculum skills we have for this grade yet."


def handle_plan(state: State, body: dict, device: str) -> tuple[int, dict]:
    req = None
    try:
        req = lesson_plan.Request.parse(body)
        hit = state.store.get_plan(req.cache_key())
        if hit is not None:
            return 200, {**hit, "cached": True}
        if state.known_not_covered(req.cache_key()):
            return 422, {"error": "topic_not_covered", "message": NOT_COVERED_MESSAGE}
        if not state.take_quota(device):
            return 429, {"error": "daily_limit", "message": "Daily limit reached. The offline plan still works."}
        plan = lesson_plan.make_plan(state.client, body, state.store.curriculum())
        state.store.put_plan(req.cache_key(), plan, lesson_plan.MODEL)
        return 200, {**plan, "cached": False}
    except lesson_plan.PlanError as e:
        if e.code == "topic_not_covered":
            state.remember_not_covered(req.cache_key())
        return e.status, {"error": e.code, "message": e.message}
    # Any failure below means the app shows its offline plan instead.
    except anthropic.AuthenticationError:
        return 503, {"error": "auth", "message": "The server is not signed in to the Claude API."}
    except anthropic.RateLimitError:
        return 503, {"error": "busy", "message": "The AI is busy. Try again soon."}
    except anthropic.BadRequestError as e:
        if "credit balance" in e.message:
            print("Claude API: no credits left in this Console organization.")
            return 503, {"error": "no_credits", "message": "The AI is not available right now."}
        print("Claude API bad request:", e.message)
        return 502, {"error": "api_bad_request", "message": "The AI request failed."}
    except anthropic.APIStatusError as e:
        print("Claude API error:", e.status_code, e.message)
        return 503, {"error": "api", "message": "The AI is not available right now."}
    except anthropic.APIConnectionError:
        return 503, {"error": "offline", "message": "The server can't reach the AI."}
    except TypeError as e:
        # The SDK raises this when no credentials are set at all.
        if "authentication" not in str(e):
            raise
        return 503, {"error": "auth", "message": "The server is not signed in to the Claude API."}


def make_handler(state: State):
    class Handler(BaseHTTPRequestHandler):
        def _send(self, status: int, payload: dict) -> None:
            data = b"" if status == 204 else json.dumps(payload, ensure_ascii=False).encode("utf-8")
            self.send_response(status)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(data)))
            self.send_header("Access-Control-Allow-Origin", ALLOWED_ORIGIN)
            self.send_header("Access-Control-Allow-Headers", "Content-Type, X-Device")
            self.end_headers()
            self.wfile.write(data)

        def do_OPTIONS(self):
            self._send(204, {})

        def do_GET(self):
            if self.path == "/health":
                state.store.curriculum()
                self._send(200, {"ok": True, "model": lesson_plan.MODEL,
                                 "curriculum": state.store.source})
            else:
                self._send(404, {"error": "not_found"})

        def do_POST(self):
            if self.path != "/lesson-plan":
                return self._send(404, {"error": "not_found"})
            length = int(self.headers.get("Content-Length") or 0)
            if length > 4096:
                return self._send(413, {"error": "too_large"})
            try:
                body = json.loads(self.rfile.read(length) or b"{}")
                if not isinstance(body, dict):
                    raise ValueError
            except ValueError:
                return self._send(400, {"error": "bad_json"})
            device = (self.headers.get("X-Device") or self.client_address[0])[:64]
            self._send(*handle_plan(state, body, device))

    return Handler


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=8787)
    args = parser.parse_args()
    store = Store.from_env()
    state = State(anthropic.Anthropic(), store)
    count = len(store.curriculum())
    print(f"Curriculum: {count} skills from {store.source}", flush=True)
    server = ThreadingHTTPServer((args.host, args.port), make_handler(state))
    print(f"Lesson-plan server on http://{args.host}:{args.port} (model {lesson_plan.MODEL})", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()
