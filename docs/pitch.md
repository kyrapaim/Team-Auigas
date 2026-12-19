# Pitch blueprint (Engineer output for E3 Mission Package v1)

Status: draft. Items marked `[Unknown — owner to set]` need a decision from the team. Fernando's quotes are **paraphrased from field notes**, not verbatim. Outside numbers come from `docs/evidence.md`.

## 1. The problem
**Central problem: a school that feels detached from the community, and young people who rarely see a nearby, visible path to legal success.**

- Paraphrased from Fernando (barbershop owner, 17 years in the community): "Out of 10, 2 or 3 manage to break through. The rest don't." "The examples that exist don't show themselves." School and family have to be in it together.
- How the others connect: crime recruits younger when there is no visible alternative; health, sanitation and low internet access make everyday life harder, but he ranks education first.
- Method: semi-structured interview and contextual inquiry with one local merchant. Roles: Pedro (questions), Dani (photos), Marcus (observer), Kyra (notes).
- Limit: one interview. We should say so on stage and list who we still want to hear from (a teacher, a parent, a student).

## 2. The evidence
See the interview → data → source table in `docs/evidence.md` (section 3) and the Perus crime table (section 2b). Honest points to show:
- Supports Fernando: Saeb adequate math 5.2% (2023) to 8.5% (2025); 41.7% of 14–29-year-olds who left school did it to work (PNAD 2023).
- Context, not proof: SSP-SP shows 722 intentional bodily injuries and 10 homicide victims in Jan–Oct 2026 in the 046 DP, while property crime fell versus 2025. This does not show recruitment.
- Counterpoint: Fernando says mobilization is lacking; Perus also has a long history of collective action (Queixadas, Quilombaque).
- Gaps (unverified data): Perus-level dropout, IDEB and youth-specific crime figures. See evidence.md section 4.

## 3. The solution
**Concept (one sentence):** a free, phone-first assistant that gives residents plain-language answers from trusted official sources and always points to real services.

**Users:** parent, student, teacher, small merchant.

| Pillar | What the AI does | Sample question | Main user | Status |
|---|---|---|---|---|
| Safety | Answers from official SSP-SP data for 046 DP – Perus, with dates, limits and 190/192/188 | "Está seguro para meu filho ir à escola?" | Parent | **Working** (this repo) |
| Education | Explains homework step by step, hints before answers; suggests parent follow-up | "Me ajuda a entender fração" | Student, parent | Concept |
| Health | Explains how to use the SUS health post (UBS), what to bring, when to go to urgent care | "Meu filho está com febre, onde vou?" | Parent | Concept; refers to SUS/192, no diagnosis |
| Entrepreneurship | Drafts a promo post, organizes costs, first steps to formalize as MEI | "Como divulgo minha barbearia?" | Merchant | Concept |

**AI type and tools**
- Working demo: rule-based assistant grounded only in `data/ssp_perus.json`. Why: free, runs offline after install, no API key, cannot invent numbers, Brazilian Portuguese. Trade-off: it only understands the questions it has rules for.
- Data: SSP-SP public JSON API, refreshed by `scripts/fetch_ssp.py` (monthly data, about a month behind).
- Planned: a conversational LLM for open questions, constrained to retrieved sources. `[Unknown — owner to set]`: which free-tier model and key. Voice: `speech_to_text` and `flutter_tts` packages (free, no key) use the device or browser speech services; Portuguese quality and offline behavior `[Unknown — to verify on a phone]`.

**Feature candidates (compared)**

| Candidate | Effort | Impact | Risk |
|---|---|---|---|
| A. Safety data assistant (recommended, built) | Low: data API works | Medium: grounded, shows real numbers | Low: cached data fallback |
| B. Entrepreneurship helper | Medium: needs LLM | Medium | Medium: depends on key and quota |
| C. Education tutor with integrity mode | High: pedagogy, evaluation | High | High: cheating, minors' privacy |

**MVP (done):** chat screen, 3 suggested questions, intents for robbery, theft, assault, homicide, sexual violence, overview, emergency and distress; same-period comparison with year-before; source and date on every answer; emergency banner always visible.
**Left out:** accounts, per-incident or per-street data, LLM, other districts.
**Build stages:** (1) data fetch ✅ (2) answer rules + tests ✅ (3) Flutter UI ✅ (4) voice input and read-aloud ✅ (built; microphone recognition not verified on a real device) (5) LLM for open questions `[Unknown]` (6) other pillars as concepts in slides.

**Barriers addressed:** free (no paid service); low data (data file is bundled; the web build is about 40 MB because of the Flutter engine, so a phone install is preferable, `[Unknown — not measured on a phone]`); simple language; voice (speech-to-text and read-aloud in pt-BR, using the device or browser speech services; not tested on a phone); available any hour; digital literacy via suggestion buttons so people learn by tapping.

**Public school strategy** (hypotheses to test with teachers, from the team's interview questions): start with teachers who already want the tool; show it as an assistant, not a replacement; use hint mode and "show your steps" to protect academic integrity; send a short summary to parents so school and family work together.

**Community engagement:** local success stories (Fernando's grandfather from Piauí; Raul, 27 years in the business, owns a car and a motorcycle), circle talks, collective challenges. Paid teen roles to help ("if it were a paid role, there would be a line", paraphrased).

**Ethics and safety:** no personal data stored; no accounts; minors' questions are not saved. The AI never replaces a doctor, the police or a teacher. It refers to 190, 192, 188, plus 180 (women) and 100 (children's rights) for violence. Crime numbers are shown with their limits so they do not label a neighborhood.

## 4. The AI-created surprise
| Idea | Format | Length | AI tools | Effort |
|---|---|---|---|---|
| 1. "10 kids" animation: 10 figures, 2–3 light up | Animated graphic | ≤ 60 s | AI image/video generator `[Unknown — owner to set]` | Medium |
| 2. Live TikTok-style demo of the assistant on a phone | Screen recording + live | 30–45 s | The working app | Low |
| 3. Fernando's voice as a short film (voices re-recorded, not cloned) | Short video | ≤ 60 s | AI images + voice-over | High |

**Recommended: idea 1, closing with idea 2.** Place it in the opening to set the problem, then show the live demo in the middle.

**Script (≈ 60 s).** Lines marked *(paraphrased, Fernando)* come from field notes, not verbatim. Unmarked lines are written by the team and are not resident quotes.
1. (0–10 s) Ten kids in school uniforms walk to school. Voice: "Out of 10, two or three break through. The rest don't." *(paraphrased, Fernando)*
2. (10–25 s) The street: a barbershop, a mother, a phone. Voice: "The school feels far away. The examples that exist don't show themselves." *(paraphrased, Fernando)*
3. (25–40 s) A parent asks the phone a question in Portuguese; the assistant answers with real data and "ligue 190 em emergência". Voice (team line, not a resident quote): "Information should be free, simple, and honest."
4. (40–55 s) Raul with his car and motorcycle; the grandfather who came from Piauí. Voice: "There is a legal path. Young people need to see it." *(paraphrased, Fernando)*
5. (55–60 s) Title card with project name `[Unknown — owner to set]` (team tagline, not a quote): "Ask. Learn. Together."

## 5. Slide outline
1. Title and one-sentence idea.
2. Fernando in his words (paraphrased) + method and roles.
3. The central problem and how safety, health and sanitation connect.
4. Evidence table (interview → data → source).
5. Perus in numbers (SSP-SP table, with caveats).
6. Who we serve (student, teacher, parent, merchant).
7. The solution by pillar.
8. Live demo: the safety assistant.
9. How it works: tools and why (cost, low data, Portuguese).
10. Barriers we remove.
11. Schools and families: teachers, integrity, parents.
12. Community: success stories, circle talks, challenges.
13. Ethics and safety: who we refer to.
14. The AI-made surprise (video).
15. What's next and what we still need to learn.

## 6. Workstreams, milestones, risks
No dates or budgets are set. `[Unknown — owner to set]` showcase date, who codes, who films.
- **Workstreams:** product (app and data), research (evidence and interviews), pitch (slides, script), surprise (video), ethics review.
- **Milestones:** data and app working ✅ → pitch deck drafted → surprise produced → rehearsal with fallback → showcase.
- **Risks:** SSP API down (use bundled data); LLM quota (demo does not need it); single-interview bias (say so); stigma from crime data (show limits).
- **Validation:** show the demo to 2–3 parents and one teacher and note what they ask that the rules cannot answer; check each number on screen against `data/ssp_perus.json`.

## 7. Open questions for a Brazil resident on the team
Which routes do kids take to school? Do parents ask these safety questions, and who do they ask now? Which words do people use for "roubo", "furto", "assalto"? Is the 046 DP what residents mean by "Perus"? Would a teacher let students use this in class?
