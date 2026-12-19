# Phase 0 · 19 December 2026

Fetched origin/main at 09797428570dbf6533436263a5c997276954ca0f (merge #2, lesson-plan-api, e75ba40). Original main clean. Isolated branch curriculum/math-pilot. Python 3.12, declared server dependencies, python -m pytest -q server/tests passed 33/33 before edits. No live generation.

## Contract observed in source

- flutter_application_1/lib/portal/parent.dart and ai_plan.dart expose grades 1–9, 3–60 minutes and Porcentagens, Frações, Números decimais, Área e perímetro, Equações, Medidas or typed topics. Parent AI action depends on a configured server. The built-in percentages lesson remains available. student.dart has percentages for ENEM. This is separate from a dedicated AI exam selector.
- server/lesson_plan.py accepts grades 1–12, topic length 2–80, student or parent, pt or en. API student tests do not imply a student AI button. Retrieval filters by subject and ±1 grade, sorts keyword hits before distance then code, caps at 80. A nearby skill may outrank an exact grade. Unverified text reaches the model. The prompt sends code, source, grade and text without the verification flag. Inspect sources_verified in responses.
- server/supabase/schema.sql declares code text primary key, source/subject/text/url non-null text, grade integer 1–12, year integer, keywords text array, verified boolean and managed updated_at. JSON wraps items. No live schema inspection or credentials available here. SQL comments expect official wording. Owner policy permits original summaries with false. Howard should review this semantic difference.
- server/store.py reads Supabase first with a 300-second curriculum refresh interval and local fallback. server/app.py can return a cached plan before retrieval. Cache keys omit curriculum revision. A JSON edit alone does not refresh database rows or previously generated plans. Check source and cache state before evaluation.
- ENEM has no grade-neutral slot. Test an exam-style task using a grade 9 prerequisite. Do not label grade 9 as an INEP requirement. Agree a mapping with Howard before importing a separate matrix row.
