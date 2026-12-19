# Pilot quality review • 19 December 2026

**Hold for revision.** Five attempts, three saved plans, no human or teacher scores. This is an AI-assisted review of the original files. Proposed corrections below are separate from the generated content. No paid retries, shared database changes or expansion during review.

## Decision for Howard

Keep the three lessons out of student-facing examples until corrected. Prioritize percentage notation and the distinction between a rate and its multiplier. The sample is too small to estimate failure rates for other lessons.

**Reproduction.** The saved pilot used f18a3ef, the local four-row curriculum and Claude Opus 5.5. The runner disabled automatic fallback and retries while preserving the lesson prompt. Offline replay of all three original responses through check_plan at ea7ca2a reproduced the saved titles, steps, codes, homework and questions with zero questions dropped. No new model calls were made. The originals remain local. See [request definitions](lesson_plan_test_cases.md).

## Evidence

| Review | Case | Grade and audience | UTC attempt | Result |
|---|---|---|---|---|
| R1 | T01 | 6, parent | 18:29:20 | Inconclusive. No saved response or score. |
| R2 | T04 | 7, student | 18:30:31 | Inconclusive. No saved response or score. |
| R3 | T06 | 8, student | 18:32:38 | FAIL · 12/16 |
| R4 | T09 | 9, parent | 18:32:52 | FAIL · 14/16 |
| R5 | T10 | 9, student | 18:33:07 | FAIL · 11/16 |

The launcher records the attempt before sending, then saves the response before validation. Missing files cannot establish whether the first two calls reached the provider, incurred charges or returned an error. Keep the records. No retries requested. Leave these two cases inconclusive.

All three responses report Claude Opus 5.5, standard service and end_turn. Local JSON, no app plan cache. T06 and T09 wrote prompt cache entries and T10 read cached input. All include the target code, cite an adjacent grade too, mark sources_verified false, total 15 minutes and retain three questions. The math checks in the server did not catch errors in the prose.

## Approved rubric

| Criterion | T06 | T09 | T10 |
|---|---:|---:|---:|
| Q1 Alignment | 2 | 2 | 2 |
| Q2 Mathematical accuracy | 0 | 1 | 0 |
| Q3 Age appropriateness | 2 | 2 | 2 |
| Q4 Learning objective | 2 | 2 | 2 |
| Q5 Instructional quality | 1 | 1 | 1 |
| Q6 Practice and assessment | 1 | 2 | 1 |
| Q7 Safety and inclusion | 2 | 2 | 2 |
| Q8 Source integrity | 2 | 2 | 1 |
| **Total** | **12** | **14** | **11** |

Pass requires 14/16 and no automatic failure. A false mathematical rule triggers failure even if the worked numbers are right. No fabricated codes or serious safety violations identified. All three use accessible Portuguese, a concrete objective and low-cost materials without asking for identifying data.

### R3 · Porcentagem com planilha no papel

EF08MA04 with EF07MA02 for price changes. Clear paper alternative. Correct calculations include 10% of 100 = 10, 20% of 50 = 10, 25% of 80 = 20, and 50 less 10% = 45. Table amounts should be 3, 5 and 60 reais.

**Automatic failure.** Step 2 gives entries such as 10% but divides by 100 again. With B2 = 30 and C2 = 10%, the stated formula yields 0.03 instead of 3. The formula works only with plain 10. The same ambiguity affects homework and question 3. Teach one convention and check an actual cell value.

Suggested PT-BR correction: “Digite 10% em C2 e use =B2*C2. Com R$ 30 em B2, o resultado é R$ 3. Se você digitar apenas 10 em C2, use =B2*C2/100.”

### R4 · Duas mudanças de preço, uma taxa só

EF09MA05 with EF08MA04. Good parent-led prediction and follow-up. The steps correctly give 100 → 110 → 99 (−1%) and 200 → 240 → 216 (+8%). The independent check gives 50 × 1.2 × 1.1 = 66, a 32% increase.

**Automatic failure despite reaching the numerical threshold.** Step 4 says the result must be close to the rates used. The instruction “o resultado precisa ficar perto das taxas usadas” offers no reliable check. This is a reviewer judgment about the rule, not a calculation error in the examples. A 50% increase followed by a 50% decrease gives a 25% decrease. Replace the vague rule with a reversible calculation and identify which example the parent is checking.

Suggested PT-BR correction: “Confira a taxa aplicando-a ao preço inicial. Um aumento de 8% sobre R$ 200 resulta em R$ 216. O valor bate com o das duas etapas?”

### R5 · Porcentagens no ENEM: descontos, aumentos e mudanças em sequência

EF09MA05 and EF08MA04. The practice is BNCC-based. No evidence supports the claim about exam frequency. The plan lacks the requested comparison of competing offers. The arithmetic examples give 8, 4 and 12 for 10%, 5% and 15% of 80. A 20% discount on 60 saves 12 and leaves 48. The checks correctly give 170, 99 and a 4% drop.

**Automatic failure.** Step 2 says 20% is slightly more than one fifth. It is exactly one fifth. Step 4 confuses the factor 0.99 with the rate −1%. The factor must be reduced by 1 before converting to a percentage.

Suggested PT-BR correction: “20% é exatamente um quinto. O fator é 1,1 × 0,9 = 0,99. A taxa é 0,99 − 1 = −0,01, ou −1%.” Add an original comparison: “Em R$ 100, dois descontos de 20% e 10% levam a R$ 72. Um desconto único de 30% leva a R$ 70. Qual oferta é melhor e por quê?”

## Proposed changes for Howard

The current check_plan compares each supplied arithmetic expression with a number in its answer. Questions with empty expressions bypass that comparison. The check does not verify claims in step text or the meaning of spreadsheet inputs. All nine retained questions can coexist with a faulty explanation.

### Suggested prompt addition for review

> State whether a percentage input is a plain number or a formatted percentage. Use that convention consistently in examples, formulas, homework and answer keys. For successive changes, show the initial value, each new base, the product of the multipliers and the net percentage. Verify the result by applying the net rate to the initial amount. Use exact fraction equivalents. Describe original ENEM-style practice without unsupported claims about exam frequency.

### Offline regression checks

| Case | Fault to catch | Passing control |
|---|---|---|
| T06 | A formatted 10% cell is divided by 100 again | With a price of 30, both formatted 10% multiplied directly and plain 10 divided by 100 give 3. Verify the displayed answer, homework and key agree. |
| T09 | A proximity rule substitutes for checking the net change | Reapply the stated rate. 200 × 1.08 = 216. Also test +50% then −50% on 100, giving 75 and a net rate of −25%. |
| T10 | 20% described as greater than one fifth, or 0.99 presented as the net rate | Check 20/100 = 1/5 and (0.99 − 1) × 100 = −1. Include two offers and explain why the cheaper one wins. |

Use trusted numeric fixtures for amounts, factors and rates. Do not execute model-generated spreadsheet formulas. If a claim in prose cannot be checked mechanically, flag it for human review. Keep the original plan and record the failed step so a reviewer can reproduce the decision. Apply lesson-level checks before caching or showing content. These are recommendations only.

## Outstanding review

[Human review worksheet](lesson_plan_review.md). AC-11 and AC-12 remain incomplete for the full sample. No shared database updates or expansion are proposed.
