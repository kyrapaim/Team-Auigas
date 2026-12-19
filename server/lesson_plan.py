"""Lesson plans written by Claude, grounded in curated curriculum skills.

Flow: check the request -> find matching curriculum items -> ask Claude for a
plan in a fixed JSON shape -> check the plan (codes, minutes, math answers)
-> add sources and the "made by AI" label.

The Claude client is passed in, so tests use a fake one and cost nothing.
"""

from __future__ import annotations

import ast
import json
import operator
import os
import re
import unicodedata
from dataclasses import dataclass
from pathlib import Path

import anthropic

DATA_FILE = Path(__file__).parent / "data" / "curriculum.json"

MIN_GRADE = 6  # Augustos starts at 6º ano

MODEL = os.environ.get("LESSON_MODEL", "claude-opus-5-5")
EFFORT = os.environ.get("LESSON_EFFORT", "medium")

AI_LABEL = {
    "pt": "Gerado por IA a partir da BNCC. Revise antes de usar.",
    "en": "Made by AI from Brazil's national curriculum (BNCC). Review before teaching.",
}

# Topics the tool must not teach. It points to real services instead.
SENSITIVE = {
    "health": (
        ["saude", "doenca", "remedio", "febre", "gravidez", "health", "medicine", "sick"],
        {"pt": "Para saúde, procure a UBS (SUS). Emergência: 192.",
         "en": "For health questions, go to your local clinic (UBS, SUS). Emergency: 192."},
    ),
    "safety": (
        ["violencia", "policia", "arma", "abuso", "crime", "violence", "police", "abuse", "weapon"],
        {"pt": "Em perigo, ligue 190 (Polícia).",
         "en": "If you are in danger, call 190 (police)."},
    ),
    "emotional": (
        ["suicidio", "ansiedade", "depressao", "automutilacao", "suicide", "anxiety", "depression", "self-harm"],
        {"pt": "Para conversar, ligue 188 (CVV), de graça, a qualquer hora.",
         "en": "To talk to someone, call 188 (CVV), free, any time."},
    ),
}


class PlanError(Exception):
    """A request we answer without calling Claude, or a plan we can't use."""

    def __init__(self, status: int, code: str, message: str):
        super().__init__(message)
        self.status, self.code, self.message = status, code, message


@dataclass(frozen=True)
class Request:
    topic: str
    grade: int
    minutes: int
    audience: str  # "parent" or "student"
    lang: str = "pt"
    materials: str = ""
    subject: str = "matematica"

    @staticmethod
    def parse(body: dict) -> "Request":
        def bad(msg: str) -> PlanError:
            return PlanError(400, "bad_request", msg)

        topic = str(body.get("topic", "")).strip()
        if not 2 <= len(topic) <= 80:
            raise bad("topic must be 2 to 80 characters")
        try:
            grade, minutes = int(body.get("grade")), int(body.get("minutes"))
        except (TypeError, ValueError):
            raise bad("grade and minutes must be numbers")
        if not MIN_GRADE <= grade <= 12:
            raise bad(f"grade must be {MIN_GRADE} to 12")
        if not 3 <= minutes <= 60:
            raise bad("minutes must be 3 to 60")
        audience = body.get("audience", "parent")
        if audience not in ("parent", "student"):
            raise bad("audience must be parent or student")
        lang = body.get("lang", "pt")
        if lang not in ("pt", "en"):
            raise bad("lang must be pt or en")
        materials = str(body.get("materials", "")).strip()[:80]
        subject = fold(str(body.get("subject", "matematica")).strip())
        if not re.fullmatch(r"[a-z_]{2,30}", subject):
            raise bad("subject must be a plain word like matematica")
        return Request(topic, grade, minutes, audience, lang, materials, subject)

    def cache_key(self) -> str:
        return json.dumps([self.subject, fold(self.topic), self.grade, self.minutes,
                           self.audience, self.lang, fold(self.materials)])


def fold(text: str) -> str:
    """Lowercase without accents, so 'Porcentagens' matches 'porcentagens'."""
    t = unicodedata.normalize("NFKD", text.lower())
    return "".join(c for c in t if not unicodedata.combining(c))


def load_curriculum(path: Path = DATA_FILE) -> list[dict]:
    return json.loads(path.read_text(encoding="utf-8"))["items"]


def sensitive_referral(req: Request) -> str | None:
    words = set(re.findall(r"[a-z-]+", fold(req.topic)))
    for keywords, message in SENSITIVE.values():
        if words & set(keywords):
            return message[req.lang]
    return None


BAND = 1        # grades either side of the student's grade
MAX_SKILLS = 80  # keeps each request small; raise if a band ever holds more


def retrieve(req: Request, items: list[dict]) -> list[dict]:
    """Every skill in the subject within the grade band. Claude picks the ones
    that fit the topic; check_plan rejects any code not sent. Skills whose
    keywords appear in the topic come first, then the closest grades."""
    words = set(re.findall(r"[a-z]+", fold(req.topic)))
    band = [it for it in items
            if fold(it["subject"]) == req.subject and abs(it["grade"] - req.grade) <= BAND]
    band.sort(key=lambda it: (not (words & {fold(k) for k in it.get("keywords", [])}),
                              abs(it["grade"] - req.grade), it["code"]))
    return band[:MAX_SKILLS]


# The fixed shape every plan comes back in (structured output).
PLAN_SCHEMA = {
    "type": "object",
    "properties": {
        "covered": {"type": "boolean"},
        "title": {"type": "string"},
        "codes": {"type": "array", "items": {"type": "string"}},
        "objective": {"type": "string"},
        "steps": {
            "type": "array",
            "items": {
                "type": "object",
                "properties": {
                    "title": {"type": "string"},
                    "minutes": {"type": "integer"},
                    "body": {"type": "string"},
                },
                "required": ["title", "minutes", "body"],
                "additionalProperties": False,
            },
        },
        "home_activity": {"type": "string"},
        "check_questions": {
            "type": "array",
            "items": {
                "type": "object",
                "properties": {
                    "question": {"type": "string"},
                    "answer": {"type": "string"},
                    "expression": {"type": "string"},
                },
                "required": ["question", "answer", "expression"],
                "additionalProperties": False,
            },
        },
    },
    "required": ["covered", "title", "codes", "objective", "steps", "home_activity", "check_questions"],
    "additionalProperties": False,
}

SYSTEM = """You write short lesson plans for Augustos, a free study app for low-income families in Perus, São Paulo, Brazil.

Who reads the plan:
- "parent": a parent or carer with little time and maybe little schooling, teaching their child at home.
- "student": a student studying alone on a phone.

Rules:
- Ground the plan only in the curriculum skills given inside <curriculum>. Choose the one to three skills that fit the topic best, and list only their codes in "codes".
- If no skill in <curriculum> fits the topic, set "covered" to false, leave the other fields empty, and stop. Otherwise set "covered" to true.
- Plain, warm, direct language. No jargon, no talking down. Short sentences.
- Use cheap things found at home (paper, pencil, coins, price tags, kitchen items). Prices in reais (R$) with simple numbers.
- Never use or ask for a child's name or any personal data.
- 3 or 4 steps; their minutes must add up exactly to the total time.
- 3 check questions. For a question with a numeric answer, put in "expression" one arithmetic expression using only numbers, + - * / and parentheses whose value is the answer (for example "40 - 40 * 10 / 100"), and write that value in "answer". For a question without a numeric answer, leave "expression" empty.
- You do not replace the teacher. If the topic needs a doctor, the police or emotional support, say so and point to SUS (192), 190 or CVV (188).
- Write every field in the language given in <lang> (pt = Brazilian Portuguese, en = English)."""


def build_user_content(req: Request, skills: list[dict]) -> list[dict]:
    """Two blocks: the grade band (same for many requests, so it can be cached)
    and the request itself."""
    curriculum = json.dumps(
        [{"code": s["code"], "source": s["source"], "grade": s["grade"], "text": s["text"]}
         for s in skills],
        ensure_ascii=False, indent=1)
    request = (f"<lang>{req.lang}</lang>\n"
               f"<audience>{req.audience}</audience>\n"
               f"<grade>{req.grade}</grade>\n"
               f"<total_minutes>{req.minutes}</total_minutes>\n"
               f"<materials>{req.materials or 'paper and pencil'}</materials>\n"
               f"<topic>{req.topic}</topic>")
    return [
        {"type": "text", "text": f"<curriculum>\n{curriculum}\n</curriculum>",
         "cache_control": {"type": "ephemeral"}},
        {"type": "text", "text": request},
    ]


def call_claude(client: anthropic.Anthropic, req: Request, skills: list[dict]) -> dict:
    response = client.beta.messages.create(
        model=MODEL,
        max_tokens=16000,
        betas=["server-side-fallback-2026-07-01"],
        fallbacks="default",  # if a safety check declines, retry on a fallback model
        thinking={"type": "adaptive"},
        output_config={"effort": EFFORT, "format": {"type": "json_schema", "schema": PLAN_SCHEMA}},
        system=SYSTEM,
        messages=[{"role": "user", "content": build_user_content(req, skills)}],
    )
    if response.stop_reason == "refusal":
        raise PlanError(422, "refused", "The AI declined this topic.")
    if response.stop_reason == "max_tokens":
        raise PlanError(502, "too_long", "The plan was cut off.")
    text = next((b.text for b in response.content if b.type == "text"), None)
    if text is None:
        raise PlanError(502, "empty", "The AI returned no plan.")
    try:
        return json.loads(text)
    except json.JSONDecodeError:
        raise PlanError(502, "bad_json", "The AI returned an unreadable plan.")


# --- Checks on the plan ------------------------------------------------------

_OPS = {ast.Add: operator.add, ast.Sub: operator.sub, ast.Mult: operator.mul,
        ast.Div: operator.truediv, ast.USub: operator.neg, ast.UAdd: operator.pos}


def safe_eval(expr: str) -> float | None:
    """Evaluate + - * / on numbers only. Anything else returns None."""
    if len(expr) > 100:
        return None
    try:
        tree = ast.parse(expr.replace(",", "."), mode="eval")
    except SyntaxError:
        return None

    def ev(node):
        if isinstance(node, ast.Expression):
            return ev(node.body)
        if isinstance(node, ast.Constant) and type(node.value) in (int, float):
            return float(node.value)
        if isinstance(node, ast.BinOp) and type(node.op) in _OPS:
            return _OPS[type(node.op)](ev(node.left), ev(node.right))
        if isinstance(node, ast.UnaryOp) and type(node.op) in _OPS:
            return _OPS[type(node.op)](ev(node.operand))
        raise ValueError(node)

    try:
        return ev(tree)
    except (ValueError, ZeroDivisionError):
        return None


def number_in(text: str) -> float | None:
    """The first number in an answer: 'R$ 36,00' -> 36.0, '1.250,50' -> 1250.5."""
    m = re.search(r"-?\d[\d.]*(?:,\d+)?", text)
    if not m:
        return None
    raw = m.group(0)
    if "," in raw:
        raw = raw.replace(".", "").replace(",", ".")
    elif raw.count(".") > 1 or re.fullmatch(r"-?\d{1,3}(\.\d{3})+", raw):
        raw = raw.replace(".", "")
    try:
        return float(raw.rstrip("."))
    except ValueError:
        return None


def fit_minutes(steps: list[dict], total: int) -> None:
    """Make step minutes add up to the total (the model is asked to, but check)."""
    have = sum(max(0, s["minutes"]) for s in steps)
    if have == total:
        return
    if have <= 0:
        for s in steps:
            s["minutes"] = 0
    else:
        for s in steps:
            s["minutes"] = max(1, round(max(0, s["minutes"]) * total / have))
    steps[-1]["minutes"] = max(1, total - sum(s["minutes"] for s in steps[:-1]))


def check_plan(plan: dict, req: Request, skills: list[dict]) -> dict:
    if not plan.get("covered"):
        raise PlanError(422, "topic_not_covered",
                        "This topic doesn't match the curriculum skills we have for this grade yet.")
    allowed = {s["code"] for s in skills}
    unknown = [c for c in plan["codes"] if c not in allowed]
    if unknown:
        raise PlanError(502, "unknown_code", f"The AI cited codes it was not given: {unknown}")
    if not plan["codes"]:
        raise PlanError(502, "no_code", "The AI cited no curriculum code.")
    if not plan["steps"]:
        raise PlanError(502, "no_steps", "The plan has no steps.")
    fit_minutes(plan["steps"], req.minutes)

    kept, dropped = [], 0
    for q in plan["check_questions"]:
        expr = q["expression"].strip()
        if expr:
            want, got = safe_eval(expr), number_in(q["answer"])
            if want is None or got is None or abs(want - got) > 0.005:
                dropped += 1
                continue
        kept.append({"question": q["question"], "answer": q["answer"]})
    plan["check_questions"] = kept
    plan["dropped_questions"] = dropped
    return plan


# --- Whole flow --------------------------------------------------------------

def make_plan(client, body: dict, items: list[dict] | None = None) -> dict:
    req = Request.parse(body)
    referral = sensitive_referral(req)
    if referral:
        raise PlanError(422, "referral", referral)
    skills = retrieve(req, items if items is not None else load_curriculum())
    if not skills:
        raise PlanError(422, "topic_not_covered",
                        "We don't have curriculum skills for this subject and grade yet.")
    plan = check_plan(call_claude(client, req, skills), req, skills)
    cited = [s for s in skills if s["code"] in plan["codes"]]
    plan["sources"] = [{"code": s["code"], "source": s["source"], "year": s["year"],
                        "url": s["url"], "text": s["text"]} for s in cited]
    plan["sources_verified"] = all(s["verified"] for s in cited)
    plan["label"] = AI_LABEL[req.lang]
    plan["minutes"] = req.minutes
    plan.pop("covered", None)
    return plan
