# Updating the pilot

1. Check current main, supported topics, actual schema and official source edition. Record page, year basis and permissions in the register before editing. Never infer a grade from an exam name.
2. Preserve items and the nine client fields. Check each code against its page. Write independent Portuguese descriptions while unclear. Recheck official text character by character and record permissions and owner decision before setting true. Keep municipal material link-only.
3. Run python -m pytest -q server/tests from the repository root. Run the offline check in lesson_plan_test_cases.md. Compare expected grade, code and actual candidate ordering. Review collision risk as bands approach 80.
4. In an authorized environment inspect only the four pilot codes and schema. Compare all nine fields and updated_at. Record missing, identical and conflicting rows. Keep a private before-image for rollback. Show the owner a sanitized diff and obtain write approval. Stop on concurrent changes or an unrelated code collision. Avoid a blind seed.
5. Apply only approved differences in a transaction. Compare returned rows with JSON by code, ignoring managed timestamps. Roll back mismatches. For post-commit correction seek approval to restore unchanged-since-write originals or remove only confirmed new pilot rows. Never clear shared caches.
6. Confirm curriculum source after refresh. Use an isolated local store with no shared credentials for paid pilot runs after approval. Record cached responses separately. Recheck actual cited skills, arithmetic and language. Keep the five human reviews independent of automated checks.
7. Open a branch PR for Howard. Expand only after owner approval. Reconcile full coverage against the official skill list then.
