# Response to first-pitch feedback (Team Auigas)

Date: 2026-12-18. Feedback received after the first pitch on day 5. This file answers the reviewers' questions and lists what we changed for each suggestion. The "original look for Augustos" suggestion is set aside for now, by team decision.

Status words used below:
- **Works now:** built, tested, and runs in the app today.
- **Simulated:** shown in the demo but not real yet (for example, a fictional profile).
- **Planned:** designed, not built.

## 1. Answers to the reviewers' questions

Each answer has a short version you can say out loud.

### "What exactly is your solution, and what examples can you show of it in use?"
**Say:** "Augustos is a free study buddy on the phone. Today it does one thing well: ENEM math practice on percentages. A student answers 5 questions, gets a hint before the answer, and sees what to practice next. We'll show it live."

- **Works now:** the ENEM percentages practice in the app (web link, phone screen). Five questions per round, one for each of four skills (percent of a number, discount, increase, "what percent is it?") plus one extra on the weakest skill.
  - A wrong answer gets a hint. A second wrong answer gets the worked solution.
  - A progress screen shows right on the first try, right with a hint, or "let's practice again", plus the next step.
  - Each question has a flag button: "confusing" or "answer looks wrong".
- **Works now:** the safety assistant (official SSP-SP data for Perus, with referrals to 190, 192 and 188). It stays in the app as a second feature.
- **Planned:** parent lesson plans, other subjects, other grades.

### "Can learners create lesson plans on their own?"
**Say:** "Yes. A student picks a topic, a goal, how many minutes a day and how many days a week. Augustos builds a week-by-week plan from our roadmap lessons and practice, and the student ticks off each day. The plan is put together by code, not written by AI, and it stays on the phone."

- **Works now (study portal prototype, "Meu plano de estudo"):**
  - The student chooses the topic (math: percentages, or science: water), the goal (school test, ENEM, or learning on their own), 10 to 30 minutes a day, and 2, 3 or 5 days a week.
  - The app fits the roadmap lessons and practice into daily sessions in roadmap order, then shows weeks and days. Each activity opens its lesson or practice.
  - If the student has taken the check-in and got every percentages question right, the plan skips the first lesson.
  - The ENEM goal adds the official past exams on the Inep website.
  - The student marks each day as done, and the home screen shows "Dia X de Y".
  - Two lessons in the percentages plan ("O que significa 10%?" and "Compare duas ofertas") are not in the app yet and are marked "em breve" (coming soon).
- **Also works now:** students build their own practice set (subject, number of questions, difficulty), and the check-in suggests a lesson.
- **Not AI, and we say so:** the parent "Gerar aula" button fills a fixed lesson template and stretches it to the time chosen. Neither it nor the student plan is written by AI.
- **Planned:**
  - AI-written plans from a named free source, through the Claude API.
  - For younger kids, a parent reviews AI-written plans.
- **Team decision needed:** whether younger kids make plans alone or with a parent. The age cutoff is still open.

### "Is it accessed through WhatsApp?"
**Say:** "Not today. It's a web link that opens in any phone browser, with no download. WhatsApp is a later step, because it brings message costs and a business verification process we haven't checked yet."

- **Works now:** a web app link (or QR code). It also builds for Android.
- **Planned (stretch):** a WhatsApp version.
- **Cost:** WhatsApp Business Platform pricing for our case is unverified data.

### "Are you using any APIs, including any that support Portuguese?"
**Say:** "The practice runs on the phone with no AI and no internet. Voice uses the phone's or browser's own Brazilian Portuguese speech engine. For lesson plans we plan to use the Claude API, which supports Portuguese."

| Piece | What it uses | Portuguese | Status |
|---|---|---|---|
| Practice questions and answers | Our own code (templates; answers calculated) | Written in Brazilian Portuguese, with English captions | Works now |
| Voice in and out | Device or browser speech engine, through the `speech_to_text` and `flutter_tts` packages, set to pt-BR | pt-BR when the device supports it; quality untested with residents | Works now (opt-in, with a privacy notice) |
| Safety data | SSP-SP official monthly data for Perus | Portuguese source | Works now |
| Lesson plans | Claude API (Anthropic) | Anthropic lists Portuguese among supported languages (check their "Multilingual support" page before quoting a score) | Planned |

## 2. What we did with each suggestion

### Start focused (one reliable learning journey)
- **Done:** we picked one learner group (high-school students preparing for ENEM), one subject (math), and one topic (percentages).
  - The journey: choose the topic → do a short activity → review progress.
  - It's in the app now, in `flutter_application_1/lib/practice.dart` and `practice_screen.dart`.
- **Tested:** 6 automated tests, including the full journey.
  - The generator test checks 8,000 generated questions: every answer is a whole number or exact cents, and every answer matches its worked solution.
  - All app tests pass (28 as of 2026-12-18).
- **Next:** three clean live runs on a phone before the showcase, plus a recorded backup in case the demo fails.

### Use trusted content
- **Done:**
  - Questions are built by code from team templates, and every answer is calculated, never guessed.
  - The app says clearly that they are "ENEM-style, not official INEP questions" and "not yet reviewed by a teacher".
  - Students can flag confusing or wrong questions. Flags show on the progress screen. In this prototype they stay on the device and are not sent anywhere.
- **Next:** link each topic to free Brazilian sources. Candidates, with reuse conditions still to check (none is "approved" yet):
  - INEP: past ENEM exams and answer keys (official, free).
  - Khan Academy in Portuguese (free).
  - OBMEP's Portal da Matemática (free).
  - BNCC, as the curriculum reference.
- **Next:** a named person (a teacher or a math-strong teammate) reviews the templates. Until then, the "not reviewed" label stays.
- **If AI-written content is added:** the AI drafts only from one named source text, and a person checks it before students see it. Until then it is labeled "AI-drafted".

### Design for your users
- **Done:**
  - Brazilian Portuguese first, with English captions that judges can turn on or off (the "EN" button).
  - Voice in (answer by speaking a number) and voice out ("Ouvir"), next to normal text input.
  - The app states: "Works offline once open. Voice may need internet."
- **Measured:** the main app file is about 2.7 MB, or about 0.8 MB compressed (measured 2026-12-18 on the release web build). The first load also downloads Flutter's rendering engine, so the real first-load size is larger and still has to be measured in a browser. After that, the practice runs without data.
- **Next:**
  - A Brazilian teammate reviews all child-facing text.
  - Test on a low-end Android phone.
  - Measure the full first-load size.

### Protect children's privacy
- **Done:**
  - The demo uses a fictional profile ("Ana, 17, fictional profile").
  - There is no account and no name to type in.
  - Nothing is sent anywhere.
  - Since 2026-12-18 the app saves a little on the phone only, so work isn't lost on restart: the ENEM practice rounds (questions and how each was answered) and flags, and in the study portal the study plan's choices and days done, the last check-in scores, saved question ids, and the language and theme. No names, no account, no free text. The child in the parent screens (Lia) is fictional and labeled sample data.
  - The microphone is opt-in, with a notice that the phone's speech service may process the audio.
  - A "delete my data" button on the home screen ("Apagar meus dados deste aparelho") erases all of it after a confirmation that says what goes and that it can't be undone. This matters on a shared phone, such as a parent's.
- **Still to do:** a check of Brazil's rules on children's data (LGPD).

### Plan for cost
- **Today:** the practice and safety features use no paid API. Cost per student is zero, apart from hosting a static web page.
- **Planned lesson plans (Claude API).** This is an estimate, not a measurement. Assumptions: about 3,000 input tokens (one source text plus instructions) and 800 output tokens per plan. Prices are Anthropic list prices per million tokens, as recorded in November 2026; check the pricing page before quoting.

| Model | Price (input / output per 1M tokens) | Per plan | Per 1,000 plans |
|---|---|---|---|
| Claude Haiku 5.5 | $0.10 / $0.50 | about $0.0007 | about $0.70 |
| Claude Sonnet 5.5 | $2 / $10 | about $0.014 | about $14 |
| Claude Opus 5.5 | $4 / $20 | about $0.028 | about $28 |

- **Technical limits to record:**
  - The API key must live on a server, never in the app.
  - Rate limits and free credits are unverified data.
  - Voice depends on the device's speech engine.
  - Without a server, plans can't be generated, so the practice keeps working and plans wait.

### Add motivation
- **Done:**
  - Stars per round (2 for right on the first try, 1 for right with a hint), a list of the learner's rounds, and "next step" advice.
  - Badges (added 2026-12-18), worked out from the rounds saved on the phone. Seven badges reward effort as well as right answers: first round, "kept going" (right after a hint), three rounds, 10 right on the first try, all 4 skills, a perfect round, and flagging a question for review. The screen shows the next two badges and what's left to get them.
  - Badges stay on the phone. No one else sees them, and there is no ranking.
  - The study plan tracks days done ("Dia 2 de 6").
- **Planned, with a privacy twist (team decision 2026-12-18: not built for the showcase, because sharing progress between phones needs a server):** team challenges, where a small group sets a weekly goal together.
  - Teams use nicknames, and only the team sees its own progress.
  - There is no public leaderboard with minors' names: rankings can embarrass kids who are behind, and they expose children's data.
  - A class or team total ("our team did 40 questions this week") gives the same push without ranking individuals.

### Strengthen the presentation
- **Done:** the deck now has a slide that splits the project into works now, simulated, and planned, and a slide for the live journey. Speaker notes and the presenter script are updated.
- **Next:** rehearse the full flow with a timer, including the live demo (about 60 seconds) and the backup recording.

## 3. Demo script: one learning journey (about 60 seconds)

1. Open the link on a phone. "This is Augustos. No download, no account."
2. The app opens on the student portal. Tap "Praticar agora" under "Porcentagens no ENEM". "Ana is a fictional 17-year-old preparing for ENEM."
3. Tap "Começar". Read question 1 aloud, or tap "Ouvir".
4. Type a wrong answer on purpose. "Wrong answers get a hint, not the answer."
5. Type the right answer. "Now it shows the steps."
6. On another question, tap the flag. "If something is confusing or wrong, students tell us."
7. Finish and show the progress screen. "Right on the first try, right with a hint, and what to practice next. It's saved on this phone only, with no name, and nothing is sent."

**Backup:** if Wi-Fi fails, the app still runs once it's open. If the phone fails, play the recording.

## 4. Open decisions for the team
- The age at which a student can create their own study plan.
- Who reviews the math templates, and by when.
- Which free sources we link first, after checking their reuse conditions.
- Whether the safety assistant is still shown at the showcase, or only the ENEM journey. (Added 2026-12-18: the study portal prototype built from Figma is a third option.)
- Which Claude model to use for plans (cost table above), and where the key is hosted.
- "Diagnóstico sem nota" (Figma and app) or "placement quiz" (mission package): pick one name.
- Neutral wording for the student in Portuguese: the Figma copy says "Bem segura" and "você se sentiu segura".
- Rename "Passo Perto" and "Águia" in the Figma file. The app already says Augustos.
