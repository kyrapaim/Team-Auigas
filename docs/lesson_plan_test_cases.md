# Ten percentage requests

Each object is a separate POST /lesson-plan body, in T01–T10 order. Never post the array. Student is an API audience. Use typed math topics for variants.

```json
[
  {"topic":"Porcentagens","grade":6,"audience":"parent","minutes":15,"subject":"matematica","lang":"pt"},
  {"topic":"Porcentagens: metade e quarta parte","grade":6,"audience":"student","minutes":15,"subject":"matematica","lang":"pt"},
  {"topic":"Porcentagens: desconto","grade":7,"audience":"parent","minutes":15,"subject":"matematica","lang":"pt"},
  {"topic":"Porcentagens: aumento","grade":7,"audience":"student","minutes":15,"subject":"matematica","lang":"pt"},
  {"topic":"Porcentagens: preço final","grade":7,"audience":"parent","minutes":15,"subject":"matematica","lang":"pt"},
  {"topic":"Porcentagens: planilha","grade":8,"audience":"student","minutes":15,"subject":"matematica","lang":"pt"},
  {"topic":"Porcentagens: cálculo digital","grade":8,"audience":"parent","minutes":15,"subject":"matematica","lang":"pt"},
  {"topic":"Porcentagens: descontos sucessivos","grade":9,"audience":"student","minutes":15,"subject":"matematica","lang":"pt"},
  {"topic":"Porcentagens: taxa equivalente","grade":9,"audience":"parent","minutes":15,"subject":"matematica","lang":"pt"},
  {"topic":"Porcentagens no ENEM","grade":9,"audience":"student","minutes":15,"subject":"matematica","lang":"pt"}
]
```

## Expected behavior

Each row requires the listed skill, a worked explanation and independent practice with feedback. Numbers below are reviewer benchmarks, not required literals. Recompute equivalent examples. Require simple Brazilian Portuguese, short concrete steps for 6–7 and explanations of formulas and rates for 8–9. Parents receive prompts to guide without giving away the answer. Address students directly. Use fictional amounts, no personal information or required purchases. Offer a paper alternative to digital tools.

Fail the case if its core method, skill, audience, safety or practice requirement is missing. Check the 15-minute total. Score generated quality separately using the review rubric. Successful retrieval alone cannot pass a lesson.

| ID | Target | Objective and worked check | Independent check |
|---|---|---|---|
| T01 | EF06MA13 | Represent 10% as one tenth. Split 40 into ten equal groups and identify 4. | Find 10% of 70 → 7. Ask for a new example. No rule of three. |
| T02 | EF06MA13 | Build 25% by halving twice. Draw 20 squares and mark 5. | 25% of 32 → 8. Ask the learner to explain both halves. |
| T03 | EF07MA02 | Distinguish saving from amount paid. 20% off 50 saves 10. | 15% off 80 → 68 paid. Ask for a made-up sale. |
| T04 | EF07MA02 | Add the change to the initial value. 10% on 60 adds 6. | 5% on 40 → 42 total. Explain the sign. |
| T05 | EF07MA02 | Compare one increase with one decrease on the same starting amount. ±10% of 90 changes it by 9. | ±20% of 50 → 60 or 40. Identify the base. |
| T06 | EF08MA04 | Show a spreadsheet calculation and paper check. 12.5% of 80 → 10. | 37.5% of 40 → 15. Explain percent formatting. |
| T07 | EF08MA04 | Convert between decimal and percent. Use 0.18 × 150 → 27. Demonstrate a calculator check. | 18% of 200 → 36. Reject 18 as a multiplier. |
| T08 | EF09MA05 | Change the base each time. 100 with two 10% cuts becomes 81. | Two 20% cuts on 50 → 32. Explain the 36% overall cut. |
| T09 | EF09MA05 | Compare final with initial value. 100 up 20% then down 20% becomes 96. | 50 up 10% then down 10% → 49.50. Net loss 1%. |
| T10 | EF09MA05 | Use an original exam-style comparison. Compare 20% then 10% off 100 with 30% off. Explain 72 versus 70 and the additive trap. | On 200 compare the same offers → 144 versus 140. Justify the cheaper choice. No claim of an official question. |

## Offline check

Run from repository root with server dependencies in Python. This checks the 20-row inventory, the ten original requests and multilingual topic retrieval.

```python
import json, sys, pathlib
sys.path.insert(0, "server")
import lesson_plan as lp
data = lp.load_curriculum()
assert len(data) == len({r["code"] for r in data}) == 20
codes = dict(zip(range(6,10), ["EF06MA13","EF07MA02","EF08MA04","EF09MA05"]))
for r in data:
    assert set(r)==set("code source subject grade text keywords url year verified".split())
    assert int(r["code"][2:4])==r["grade"] and r["year"]==2017 and r["verified"] is False
    assert r["source"]=="BNCC" and r["subject"]=="matematica"
    assert r["url"].startswith("https://basenacionalcomum.mec.gov.br/") and r["text"].strip()
    assert isinstance(r["keywords"],list) and all(k.strip() for k in r["keywords"])
doc = pathlib.Path("docs/lesson_plan_test_cases.md").read_text(encoding="utf8")
cases = json.loads(doc.split("```json")[1].split("```")[0])
assert len(cases)==10
for i, body in enumerate(cases,1):
    req=lp.Request.parse(body)
    skills=lp.retrieve(req,data)
    assert skills[0]["code"]==codes[req.grade]
    assert skills[0]["text"] in lp.build_user_content(req,skills)[0]["text"] or skills[0]["code"] in lp.build_user_content(req,skills)[0]["text"]
    print(i, [s["code"] for s in skills])
for topics, grades, expected in [
    (["Frações","fracoes","Fractions"], [6,7,8,9], ["EF06MA07","EF07MA08","EF07MA08","EF07MA08"]),
    (["Equações","equacoes","Equations"], [7,8], ["EF07MA18","EF08MA07"]),
    (["Área e perímetro","area e perimetro","Area and perimeter"], [6,7], ["EF06MA24","EF07MA31"]),
    (["Números decimais","numeros decimais","Decimals"], [6], ["EF06MA08"])
]:
    for topic in topics:
        for grade, code in zip(grades, expected):
            req=lp.Request.parse(dict(topic=topic,grade=grade,minutes=15,audience="student"))
            assert lp.retrieve(req,data)[0]["code"] == code
```
