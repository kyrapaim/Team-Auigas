Version: v11 (approved by the owner 2026-12-18; covers the v10 changes too) | Date: 2026-12-18 | Previous: v10, v9 (approved)

# E3 MISSION PACKAGE

1. Project title
- [Fact] App name: Augustos. Avatar name: Augustos (the eagle mascot). [Fact, owner decision, v11] The name stays Augustos. The app screens built from Figma use Augustos (one setting in lib/portal/ui.dart). The Figma file itself still says "Passo Perto" and "Águia" and must be renamed there. [Unknown] name availability check.

2. Problem and evidence
- [Fact, owner direction, v10] One-sentence problem: kids are giving up on school, and schools are falling behind: school feels detached and disorganized and is not using current technology to push kids forward; Fernando puts the responsibility on the community and families. [Fact] Official dropout in São Paulo is low and falling, so "giving up" means disengaging and learning little, not leaving school; do not claim kids don't attend.
- [Fact] Resident voice for the new problem (paraphrased, Fernando): school is "very far away and detached"; outsiders invade the school and start fights; AI "should have been used long before. Brazil is behind"; "the government and the president can change, but the role is in our hands".
- [Fact] Previous problem sentence (v9): many kids cannot see a nearby, legal path that school leads to.
- [Fact] Resident voice (paraphrased from field notes, Fernando): "Out of 10, 2 or 3 break through"; "the examples that exist don't show themselves"; school and family must be in it together.
- [Fact] Team observation (secondhand, people at the 42 school): many kids aim at athlete or model careers and skip school; parents struggle to motivate them. [Unknown] sample; holds in Perus? Label "team observation, not validated". Keep sources anonymous.
- [Fact] Labor context in docs/labor_market.md (press reports, marked "verify"); Saeb math and PNAD in docs/evidence.md; TIC 2025: 16% of D/E users use generative AI. Perus-level education and labor data: unverified data. One interview only.

3. Objective
- [Fact] A story-led pitch deck (4 required components, English) plus at least ONE fully working feature at the showcase (hackathon brief).
- [Fact, owner direction] The Augustos vertical slice and its live demo are NOT expected to be ready, so the live-demo page was taken out of the deck. [Fact, owner decision] The working feature for the showcase is the safety assistant with opt-in voice (real SSP-SP data, built and tested). Augustos is presented as the designed next step.
- [Fact, owner direction, v10] Hero sentence: "Augustos brings the tech schools are missing into the home, so parents and kids can learn together." (v9 sentence, now replaced: "Augustos starts from the kid's dream, shows a nearby path, then builds the first steps.")
- Hero moment (3-minute demo): [Fact, owner direction] no longer a Must; the Dream -> Path page and the learning path / placement quiz page were taken out of the deck. Kept as ideas: a kid picks "football" -> sees nearby careers -> takes a short placement quiz -> sees a learning path -> does a lesson with a hint before the answer -> sees progress -> the parent view. [Fact, owner direction] The dream framing is dropped from the deck; only the honest-check hypothesis (42 observation) still mentions dreams.
- [Fact] Team features (pasted): placement test that creates a Khan-Academy-like learning path; Duolingo-like flow; AI-generated questions; reliable academic resources; parents can use AI to generate lesson plans.
- [Fact] Future plan, now a stretch-goal slide in the deck: hand the project to the 42 school so its students keep building it (project-based learning, visible results in the community). Handover pack: documentation only (ideas, progress so far, instructions for getting free AI tokens within each provider's terms; keys never shared in the code). [Fact] An intention, not an agreement; [Unknown] 42's answer.
- [Fact, owner direction] Parent feature: parents use AI to generate lesson plans to pass on to the child, and keep the child accountable (weekly goal set together; both see what was done and where the child is stuck; "a nudge, not surveillance"). Planned, not built.
- [Fact, owner direction] Lessons are pulled from reliable, free, public education sources, not written from scratch; each AI-drafted plan names its source.
- [Fact, v11] Built in the app as of 2026-12-18:
  - Safety assistant with opt-in voice (real SSP-SP data).
  - ENEM percentage practice: five questions, hint before the answer, progress screen; answers computed by code (feedback round 1).
  - Study portal prototype: 16 screens built from the Figma file (student home, practice setup, question bank, saved questions, practice question; parent overview, progress by topic, lesson planner, home lesson; learning roadmaps, math roadmap, two lessons; subject check-in, question with confidence, results). PT/EN toggle and dark mode. Opened from the app home card "Portal de estudos (protótipo)".
  - In the portal, practice and check-in math is computed by code and the check-in results come from the student's real answers. Lia's numbers in the parent screens are sample data and labeled that way. Library, Portuguese lessons and public exam questions are not built; their buttons say so.
  - [Fact, owner direction 2026-12-18] Learners build their own study plan ("Meu plano de estudo"): topic, goal, minutes a day and days a week. Code (not AI) fits the roadmap lessons and practice into daily sessions, skips the first percentages lesson after a perfect check-in, adds the Inep past exams for the ENEM goal, and tracks days done. [Fact, owner direction 2026-12-18] The plan is saved on the device and survives a restart, along with the last check-in, saved questions and the PT/EN and theme choices; nothing is sent anywhere. The ENEM practice rounds and flags are saved the same way (owner decision 2026-12-18), with no names. A "delete my data" button on the home screen erases everything after a confirmation (owner request 2026-12-18).
  - [Fact, owner request 2026-12-18] Badges in the ENEM practice: 7 badges computed from the saved rounds, rewarding effort and accuracy, private to the phone, never ranked. Teams are not built: they need a server to share progress between phones. Owner decision 2026-12-18: teams stay a planned feature for the pitch; no server for now.
  - [Fact, owner decision 2026-12-19] The app opens on the Figma student portal. Its main button ("Praticar agora") opens the ENEM practice, which now uses the portal's look. The safety assistant, the emergency numbers (190 · 192 · 188) and the "delete my data" button moved onto the portal home. The PT/EN switch now covers the whole app (it replaced the separate "EN: on/off" captions). The safety chat screen still uses the older style. Two percentages lessons in it are marked "coming soon".
  - Questions written by the Engineer for the portal (extra discount questions, check-in questions 2-5, three water questions, one reading question) are original, labeled unofficial practice, and not yet native-reviewed.
- Post-hackathon measures (proposed, no numbers): families that return weekly; lessons completed; hints used before answers.

4. Stakeholders
- [Fact, owner direction, planned] Practice questions cover many subjects (not only math), written by the Claude API from the lesson the student is on; math answers are still computed by code. Free public videos and readings are linked rather than rebuilt. [Unknown] how non-math questions are checked beyond showing the source.
- [Fact, owner direction, planned] The parent sees what the child is studying in Augustos and the lesson plans for each topic.
- [Fact, owner direction] Problem framing on slide 3: fights inside school, distracted kids, and help (free lessons, videos, AI) that goes unused. "Too few qualified teachers, resources and good lessons" in the story is team framing, unverified data for Perus.
- [Fact, owner direction, Should, planned] Older high-school students use Augustos on their own: a study plan and practice for ENEM and other college entrance exams. [Unknown] the age at which a student uses it without a parent.
- [Fact, owner direction] Users for this version: kids and students aged 7-18 (owner update; was 11-18) (through high school, before college or university); younger kids use it with their parents, who get more of the help. (Was: kids about 11-14 and their parents.) Teachers are NOT part of this version. Others: 42 students (future, stretch), judges.
- [Assumption] Default builder: the Engineer role, working under the owner's review; the team reviews and presents. [Unknown] owner to confirm.

5. Scope and exclusions
- Defaults [Assumption], owner may change:
  - Lesson topic: percentages (about 6th-7th grade, ages ~11-12). Curriculum alignment: unverified.
  - Starter dreams: football and modeling (the observed ones), plus one non-sport dream so the list isn't only the two.
  - Platform: web first (link or QR) for the showcase; measure its size; Android build only if time.
- [Fact, v11] After feedback round 1 the deck has 21 slides, including a "Live demo" slide (the ENEM percentage journey) and a "What's real today" slide (works now / simulated / planned). See docs/feedback_response.md and docs/pitch_deck.md.
- Must (deck), delivered as a draft: an 18-page (now 21-slide) interactive comic-template deck named Augustos (docs/pitch_comic/index.html, public artifact link) with: story arc; evidence slides and a theme -> data table; a parent page; "how AI helps" page; an interactive "why not Khan Academy or Duolingo?" page; the playable 60-second AI-created story; a "who benefits" page; the 42 stretch-goal page; Portuguese touches (OLA! on the cover, Obrigado! at the end); speaker notes and Q&A in docs/pitch_deck.md; team lines listed there instead of on the slides. Still to do: rehearsal plan.
- [Fact] Removed from the deck by the owner: housing and rent page (the rent row stays in the theme table), live-demo page, honest-status slide (replaced by one status line on the 42 page: built today = safety assistant and voice; parent and child experience = concept), Dream -> Path page, learning path / placement quiz page.
- Must (demo): [Fact, owner decision] the safety assistant with opt-in voice is the working, demoable feature. Portuguese WITH English captions or a PT/EN toggle (judges read English); a demo script; a fallback capture; three clean runs in a row; a phone-size screen. The Augustos slice is not a Must.
- Demo edge cases (Must, for whichever feature is demoed): bad or unsupported input is handled kindly; offline behavior is stated; a fallback capture exists. For the Augustos slice, if ever built: a wrong answer shows a hint, not the answer.
- Should: parent lesson-plan generator and shared accountability (AI, labeled, each plan cites its source); AI rewording of hints behind guardrails; a one-page HANDOFF outline for 42.
- Could (stretch, not built): hand the project to 42; practice exams for kids; PDFs; cross-device sync; free-text dreams; WhatsApp bot; notifications; other subjects; adult AI lessons. (Teacher features are out of this version.)

6. Requirements
- [Fact] Free; low data; simple language; opt-in voice with privacy notice; refers to 190/192/188; never replaces teacher, doctor or police; minors' privacy; never invent statistics.
- [Fact] Resident lines paraphrased and labeled; team lines labeled. Honest, never discouraging: keep the dream, add doors; no odds, pay or job-count claim without source and year.
- [Assumption] "Placement quiz", not "diagnostic": it places a level, never labels a child, shows strengths first, is low stakes.
- [Assumption] Math questions are generated by code from templates and the answer is computed. No AI model in the Must demo.
- [Fact, owner direction] Lessons are pulled from reliable, free, public education sources. [Unknown] the final source list, licenses and Portuguese coverage (candidates: Khan Academy, BNCC, São Paulo state curriculum). We link or cite; no copying without a license check; no source is called "approved" until that is done.
- [Assumption] Dream -> skills links are curated with a source per career.
- [Assumption] Portuguese first; native review of child-facing text, simple reading level, works on a low-end Android phone, usable with voice.
- [Assumption] No account; one shared family device; progress stays on the device. The parent view shows topic and activities. Accountability is shared and transparent: the child sees the same view as the parent (replaces the earlier "child taps share" idea; owner to confirm). Brazilian law on children's data: unverified. If AI is added, text goes to that provider: disclose and minimize.
- [Fact, owner direction] No teacher in this version. [Unknown, owner to decide] who checks the math and AI-written plans; until someone does they are labeled "not reviewed". Keys are never committed.

- [Fact, owner direction] In-app AI for parent lesson plans: the Claude API (Anthropic). Grounded prompting: one lesson text from a free public source, use only that text, cite it, simple Portuguese, say so when the answer is missing; send topic and grade only, no child data; parent reviews each plan; key server-side. [Unknown] which Claude model, cost per plan, and free credits.
- [Fact, owner decision, v11] App font: Roboto, Android's default font. Android ran on about 75% of phones in Brazil in August 2026 (StatCounter, https://gs.statcounter.com/os-market-share/mobile/brazil), so most users already read it daily. Bundled from the Flutter SDK (Apache 2.0 license in flutter_application_1/assets/fonts/); about 686 KB for four weights. Replaces the design's Inter.
- [Fact, owner request 2026-12-18] New dependency shared_preferences (Flutter's official on-device storage) to keep study plans across restarts. Local only; nothing leaves the device.
- [Fact, owner approval 2026-12-19] AI lesson plans: a small Python server (`server/`) calls the paid Claude API through the official `anthropic` SDK. Plans are grounded in curated BNCC skills (`server/data/curriculum.json`), and the server checks cited codes and math answers. The key stays on the server. The app sends only topic, grade, minutes and language, and falls back to the offline lesson. The Flutter `http` package became a direct dependency (it was already in the lock file). The curriculum wording and license are not yet verified (Kyra).
- [Fact, owner approval 2026-12-18] New dependency flutter_svg: shows the 59 Figma SVG icons (about 20 KB gzipped together) and recolors them for dark mode. It adds about 68 KB gzipped to the web app's JavaScript (897 KB with it, 829 KB without). Approval noted in pubspec.yaml.
- [Fact, owner direction] Build tools: Claude (research, evidence sourcing, code for the deck, story and app), Figma (app screens), the Figma plugin Anima (designs to front-end code), and the E3 framework (E3 Elicitor -> Mission Package -> E3 Engineer -> Return Package, with owner approval at each step). [Unknown] what Anima exports for this project; who owns each milestone.

7. Constraints
- [Fact] The schedule is relative to the showcase date (T-minus), so it works before the date is known. [Unknown] date, time limit, slide count.

8. Available inputs
- [Fact] docs/context.md, docs/evidence.md, docs/labor_market.md, docs/pitch.md, docs/pitch_comic (now the filled-in 18-page interactive deck, also published as a public artifact), docs/pitch_deck.md (speaker notes, team lines, Q&A), Flutter app (safety chat, opt-in voice), Figma screenshot, the Figma file "Project-Pitch" (sections Student portal, Parent portal, Student lessons & roadmaps, Subject check-ins; PT/EN, light/dark; design assets saved in flutter_application_1/assets/figma/), Miro table, the new Augustos mascot image (origin not recorded, not called AI-made).

9. Assumptions and gaps
- [Unknown] Which careers per dream; official-source checks pending.
- Blocking before launch: the date and time limit; who checks the math and plans (only if the Augustos slice or AI plans are shown as working).

10. Expected deliverables
- Build order, each stage with an exit gate; stop and cut when a gate fails. Done: (1) deck skeleton -> filled interactive deck; the AI-created story. Next (owner decision: safety assistant is the live feature): (2) English captions or PT/EN toggle -> (3) demo script, with edge cases (unsupported question, emergency phrases, mic denied, offline) -> (4) fallback capture -> (5) three clean runs on a phone-size screen -> (6) put the live demo into the deck's run of show. Augustos slice only if time remains.
- Deck in the comic template (done, draft); 60-second surprise (done: playable AI-created story, no voice-over or audience test yet); Q&A sheet (done, in docs/pitch_deck.md); validation plan; T-minus schedule; one-page HANDOFF outline for 42; rename checklist (deck done; Figma screens pending); pre-demo ethics checklist.
- The working feature(s), tests, and a low-data measurement. [Fact, v11] Partial measurement: web app JavaScript is 897,412 bytes gzipped (3,021,826 raw); bundled fonts add about 686 KB; SVG icons about 20 KB gzipped. Full first-load transfer on a phone: not measured yet. 23 automated tests pass.
- Return Package.

11. Acceptance criteria
- Deck test: three people outside the team read it for two minutes and write the story in two sentences; at least two match the key points [Assumption: bar ours to set].
- Every number has source and year or "unverified data"; every resident line paraphrased and labeled; 42 observation labeled unvalidated; the 42 handoff labeled an intention.
- The chosen live feature runs end to end three times in a row without error, on a phone-size screen, with English captions or a toggle and a fallback capture.
- Deck: states on a slide what is built vs concept (done: one line on the 42 page); contains a theme -> data table (done); the AI-created element exists and is labeled as AI-made (done: story page credit); no teacher or unconfirmed partnership claims.
- If the Augustos slice is built: the placement quiz places a level; the path uses only content from the named public sources; hints come before answers; every shown answer is computed or reviewed.
- Edge cases work: wrong answer, unsupported dream, offline.
- If AI is used: a wrong or unverifiable item is never shown; AI-made text is labeled and sources cited.
- Child-facing text native-reviewed; math reviewed by a named person or marked "not reviewed"; works on a low-end Android phone.
- Low data: first-load transfer size measured and reported [target Unknown]; offline behavior stated.
- Every career card sourced or marked "verify".
- Walk-through with at least one parent and one young person (or 42 student); confusions recorded and fixed or listed.
- Pre-demo ethics checklist passes: no child data leaves the device, no unchecked AI text, no odds or pay claims, referrals present.
- No invented quotes, numbers or people; composite persona labeled.

12. Risks and safeguards
- Scope creep: stop rules at each stage gate.
- Overclaiming the quiz or the AI: honest names and labels.
- Competing with Khan Academy: state our difference; link out.
- Third-party content license: check before reuse.
- Demo failure: fallback capture; three runs beforehand.
- Child data, language errors, wrong math, stale path details, stigma, medical content, 42 overpromising: as before.

13. Authorized autonomy
- [Assumption] Engineer may create and edit files in this repo and run tests. Approved so far: flutter_svg and shared_preferences (2026-12-18); the `anthropic` SDK and the paid Claude API (2026-12-19); Supabase for the server's curriculum table and plan cache, with no student data (2026-12-19). Model decision (2026-12-19): keep Claude Opus 5.5 for the showcase; revisit a cheaper model after a side-by-side test. Needs approval: commit, push, other new dependencies, .pptx, keyed or paid services, contacting 42, sharing anything new publicly.

14. Open decisions
- (Decided: the safety assistant is the working feature; the dream framing is dropped from the deck.)
- Date and time limit; who checks the math and plans; presenters; video tool; AI key; the lesson source list and licenses; 42's agreement; name check; where the lead's contact details go.
- Still-open defaults if the Augustos slice resumes: lesson topic, starter dreams, platform, builder.
- [v11] Which feature is live at the showcase: the safety assistant, the ENEM journey (deck slide 12), the study portal prototype, or a mix.
- [v11] Naming conflict: section 6 says "placement quiz, not diagnostic", but the Figma screens and the portal say "Diagnóstico sem nota" (EN: "Ungraded check-in"). Pick one.
- [v11] The Figma copy uses feminine forms for the student ("Bem segura", "você se sentiu segura"). Decide on neutral wording with a native speaker.
- [v11] Rename "Passo Perto" and "Águia" in the Figma file itself.

Changes from previous version (v9), all on the owner's direction this session
- Deck built and filled (18 pages, interactive); Portuguese hello and thank-you; team lines moved to the speaker notes doc.
- Live-demo page, honest-status slide, housing page, Dream -> Path page and learning path / placement quiz page removed from the deck.
- Users are kids and parents only; teachers removed from this version (stakeholders, exams, teacher reviewer).
- Parent feature clarified: AI lesson plans from reliable, free, public education sources, plus shared accountability. Planned, not built.
- 42 handoff added as a stretch-goal slide (intention, not an agreement).
- The AI-created surprise exists as a playable story in the deck.
- The Augustos demo is no longer a Must; the safety assistant with opt-in voice is the working feature for the showcase (owner decision).
- Mascot image replaced.
- Added an "AI tools and how we build" slide (Claude, Figma, Anima, E3 framework, milestones; roles to add).
- Dream framing replaced across the deck (cover tagline, benefit panel, Khan tab, the 60-second story) with "learn together at home"; the story now follows the new problem (school far away, schools behind, "the role is in our hands") and shows the planned parent feature.

Changes from previous version (v10), on the owner's direction 2026-12-18
- Feedback round 1: ENEM percentage practice built; deck now 21 slides with "Live demo" and "What's real today" slides.
- Study portal prototype built from the Figma file (16 screens, PT/EN, dark mode), opened from the app home.
- Name kept as Augustos in the app; Figma file rename still pending.
- Font set to Roboto (reason and source in section 6).
- flutter_svg approved as a dependency.
- Learners can build their own study plan (code-built from the roadmaps, not AI), added after approval on the owner's request.
- New open decisions: live feature choice, "diagnóstico" vs "placement quiz", gendered wording, Figma rename.

Previous versions v9 and v10 are saved in the Engineer's scratchpad.

Engineer: execute this mission within the stated constraints. Produce the
requested deliverables and evaluate them against the acceptance criteria.
