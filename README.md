# Augustos

A free, phone-first study buddy for low-income families in Brazil. Students get a starting-point check-in, a learning trail, practice and short lessons. Parents see what their child is learning and how to teach it at home. Augustos is also the name of the eagle mascot.

It started with a field interview with Fernando, a barbershop owner in a São Paulo community. Education was the most urgent need he named. His quotes in our docs are paraphrased from field notes, not verbatim. Full context: [docs/context.md](docs/context.md). Sourced data: [docs/evidence.md](docs/evidence.md).

## What the app does

- **Sign-up in comic style:** one question per screen. You pick a character (José, Maria or Augustos), say whether you're a student or a parent, then pick your grade (6º ano to 3ª série) or add up to 5 children. The account stays on the phone; there's no server login.
- **Starting-point check-in:** an ungraded diagnostic per grade band. It shows strong areas and areas that need help, tagged to BNCC skills or the ENEM reference framework.
- **Trail:** a roadmap of lessons starting from what the check-in found.
- **ENEM practice:** percentage questions built and graded by code, not by AI, so every answer shown is computed. Works offline.
- **Study plan:** a weekly calendar built by code from the trail and practice. Days whose lesson the app doesn't have yet are written by the AI lesson server.
- **AI lessons ("Crie sua aula com IA"):** a student or parent picks a topic, a grade and how many minutes they have. The lesson server writes a short plan grounded in BNCC skills.
- **Parent view:** each child's results, what they're learning, and guided activities to do together.
- **Themes and language:** Comic, Graffiti or Night, and Portuguese or English, from the top bar on every screen.

## How the AI is kept safe

- Only the topic, grade, minutes and language go to the server. No names and no results.
- Every lesson is checked twice before anyone sees it. Code recomputes each worked example, and a second Claude call reviews the rules written in words. One fix round is allowed; a plan that still fails is not shown.
- Lessons are labeled "Gerado e conferido por IA a partir da BNCC. Revise antes de usar."
- The AI never replaces a doctor, the police or a teacher. The app points to real services: 190 (police), 192 (SAMU) and 188 (CVV, emotional support).
- If the server is missing or fails, the app shows the offline lesson instead.

More: [docs/ai_safety_and_messages.md](docs/ai_safety_and_messages.md), [docs/lesson_plan_review.md](docs/lesson_plan_review.md).

## Repository layout

| Path | What's there |
|---|---|
| `flutter_application_1/` | The Flutter app. Screens are in `lib/portal/`; the comic look is `lib/portal/comic.dart` and `lib/portal/ui.dart`. |
| `server/` | Python lesson-plan server (Claude API, optional Supabase). Setup: [server/README.md](server/README.md). |
| `server/data/curriculum.json` | BNCC skill summaries the lessons are grounded in. |
| `docs/` | Research, evidence, curriculum notes, pilot reports and pitch materials. |
| `data/`, `scripts/` | Public safety data for Perus and the script that fetches it. |

## Run it

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install). The team keeps a local copy in `flutter/`, which is not committed.

**App only (no AI lessons):**

```bash
cd flutter_application_1
flutter run
```

**With AI lessons:** set up and start the server first ([server/README.md](server/README.md)), then point the app at it:

```bash
server/.venv/bin/python server/app.py --port 8787
```

```bash
cd flutter_application_1
flutter run --dart-define=LESSON_SERVER=http://10.0.2.2:8787
```

`10.0.2.2` is how the Android emulator reaches your computer. On a real phone on the same wifi, start the server with `--host 0.0.0.0` and use your computer's wifi address instead.

Never put an API key in the app, in this repo or in chat. The server reads it from your own sign-in or from `server/.env`, which is not committed.

## Test

```bash
cd flutter_application_1
flutter analyze
flutter test
```

```bash
server/.venv/bin/python -m pytest server -q
```

The server tests use a fake Claude client, so they cost nothing.

## Team

Howard, Kyra (curriculum and quality), Pedro (UI), Dani and Marcus. Field interview roles: Pedro asked the questions, Dani took photos, Marcus observed and Kyra took notes.
