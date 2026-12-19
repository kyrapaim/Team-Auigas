# Percentages pilot · 19 December 2026

## Observed locally

Four BNCC records, one per grade 6–9. Two replacements (EF06MA13, EF07MA02), two additions (EF08MA04, EF09MA05) relative to main. Four original descriptions, zero marked verified. No INEP or municipal text imported. T10 covers the existing ENEM percentages topic as grade 9 practice only.

Baseline and final python -m pytest -q server/tests both passed 33/33 with loopback access. A restricted intermediate run blocked test_server_caches_and_limits with Windows 10013. No application changes were needed. The ten test payloads passed Request.parse and retrieve. First candidates in order were EF06MA13 twice, EF07MA02 three times, EF08MA04 twice and EF09MA05 three times. Adjacent grades were also sent. Retrieval order does not prove the model selects the right skill.

## Pending decisions and risks

- No shared writes. Live schema, conflicts and before-images unknown. Inspect and compare only the four listed keys before seeking write approval. See curriculum_maintenance.md.
- No paid calls or human reviews. Proposed first batch R1–R5, five isolated requests, no paid retries. Cost unknown. Confirm a configured provider and authorization before running. Recompute answers manually and record teacher availability.
- No official ENEM grade mapping. Keep the task contextual until Howard and owner agree how to represent the matrix. Confirm edition and permissions first.
- No implementation changes. Review the free-text cache risk in ai_safety_and_messages.md. Labels should distinguish summaries from official text.
- No expansion until the owner reviews the evidence and approves. Full coverage report deferred to that phase.

See curriculum_assessment.md for the contract, curriculum_licensing.md for sources, lesson_plan_test_cases.md for reproduction and lesson_plan_review.md for independent scoring.
