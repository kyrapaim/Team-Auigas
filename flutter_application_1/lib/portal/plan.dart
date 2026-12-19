// "Meu plano de estudo": a learner builds their own study plan.
// The plan is put together by code from the roadmap lessons and practice
// already in the app. It is not written by AI. It stays on this device.
import 'package:material_ui/material_ui.dart';

import 'checkins.dart';
import 'lessons.dart';
import 'questions.dart';
import 'student.dart';
import 'ui.dart';

enum PlanTopic { percentages, water }

enum PlanGoal { school, enem, own }

/// One activity in a plan, with how long it takes.
class PlanStep {
  const PlanStep({
    required this.titlePt,
    required this.titleEn,
    required this.kindPt,
    required this.kindEn,
    required this.minutes,
    required this.open,
    this.inApp = true,
  });

  final String titlePt, titleEn, kindPt, kindEn;
  final int minutes;

  /// Which screen opens this step.
  final PlanOpen open;

  /// False when the material is not in the app yet.
  final bool inApp;
}

enum PlanOpen { discountLesson, waterLesson, discountPractice, waterPractice, notReady, enemLink }

/// The lessons a plan can use, in roadmap order.
List<PlanStep> catalog(PlanTopic topic) => switch (topic) {
      PlanTopic.percentages => const [
          PlanStep(
              titlePt: 'O que significa 10%?',
              titleEn: 'What does 10% mean?',
              kindPt: 'Aula',
              kindEn: 'Lesson',
              minutes: 8,
              open: PlanOpen.notReady,
              inApp: false),
          PlanStep(
              titlePt: 'Descontos e preços',
              titleEn: 'Discounts and prices',
              kindPt: 'Aula',
              kindEn: 'Lesson',
              minutes: 15,
              open: PlanOpen.discountLesson),
          PlanStep(
              titlePt: 'Calcule descontos · 5 questões',
              titleEn: 'Work out discounts · 5 questions',
              kindPt: 'Prática',
              kindEn: 'Practice',
              minutes: 5,
              open: PlanOpen.discountPractice),
          PlanStep(
              titlePt: 'Compare duas ofertas',
              titleEn: 'Compare two offers',
              kindPt: 'Aula',
              kindEn: 'Lesson',
              minutes: 12,
              open: PlanOpen.notReady,
              inApp: false),
          PlanStep(
              titlePt: 'Revisão: 5 questões',
              titleEn: 'Review: 5 questions',
              kindPt: 'Prática',
              kindEn: 'Practice',
              minutes: 10,
              open: PlanOpen.discountPractice),
        ],
      PlanTopic.water => const [
          PlanStep(
              titlePt: 'Para onde vai a água?',
              titleEn: 'Where does the water go?',
              kindPt: 'Aula',
              kindEn: 'Lesson',
              minutes: 15,
              open: PlanOpen.waterLesson),
          PlanStep(
              titlePt: 'Compare duas observações · 3 perguntas',
              titleEn: 'Compare two observations · 3 questions',
              kindPt: 'Prática',
              kindEn: 'Practice',
              minutes: 4,
              open: PlanOpen.waterPractice),
        ],
    };

const _enemStep = PlanStep(
  titlePt: 'Provas anteriores do ENEM (site do Inep)',
  titleEn: 'Past ENEM exams (INEP website)',
  kindPt: 'Prova pública',
  kindEn: 'Public exam',
  minutes: 15,
  open: PlanOpen.enemLink,
);

/// A day's session: a few steps that fit the time the learner chose.
class PlanSession {
  PlanSession(this.steps);
  final List<PlanStep> steps;
  int get minutes => steps.fold(0, (a, s) => a + s.minutes);
}

class StudyPlan {
  StudyPlan({
    required this.topic,
    required this.goal,
    required this.minutesPerDay,
    required this.daysPerWeek,
    required this.sessions,
    required this.skippedIntro,
  });

  final PlanTopic topic;
  final PlanGoal goal;
  final int minutesPerDay, daysPerWeek;
  final List<PlanSession> sessions;

  /// True when the check-in showed the learner already knows the first lesson.
  final bool skippedIntro;

  int get weeks => (sessions.length / daysPerWeek).ceil();
  int done = 0;
}

/// Packs the lessons into sessions of at most [minutesPerDay]. A step longer
/// than a session gets a session of its own. Pure code, no AI.
StudyPlan buildPlan({
  required PlanTopic topic,
  required PlanGoal goal,
  required int minutesPerDay,
  required int daysPerWeek,
  List<TopicResult>? checkin,

  /// Set when restoring a saved plan, so it is rebuilt exactly as it was.
  bool? skipIntro,
}) {
  var steps = catalog(topic);
  var skipped = false;
  if (skipIntro != null) {
    if (skipIntro && topic == PlanTopic.percentages) {
      steps = steps.skip(1).toList();
      skipped = true;
    }
  } else if (topic == PlanTopic.percentages && checkin != null) {
    final pct = checkin.where((r) => r.topic == Topic.percentages);
    if (pct.isNotEmpty && pct.first.answered > 0 && pct.first.right == pct.first.answered) {
      steps = steps.skip(1).toList();
      skipped = true;
    }
  }
  if (goal == PlanGoal.enem && topic == PlanTopic.percentages) {
    steps = [...steps, _enemStep];
  }
  final sessions = <PlanSession>[];
  var current = <PlanStep>[];
  var used = 0;
  for (final s in steps) {
    if (current.isNotEmpty && used + s.minutes > minutesPerDay) {
      sessions.add(PlanSession(current));
      current = [];
      used = 0;
    }
    current.add(s);
    used += s.minutes;
  }
  if (current.isNotEmpty) sessions.add(PlanSession(current));
  return StudyPlan(
    topic: topic,
    goal: goal,
    minutesPerDay: minutesPerDay,
    daysPerWeek: daysPerWeek,
    sessions: sessions,
    skippedIntro: skipped,
  );
}

/// The learner's saved plan. Kept on this device across restarts (store.dart).
final ValueNotifier<StudyPlan?> myPlan = ValueNotifier<StudyPlan?>(null);

/// Last check-in results, so a new plan can skip what the learner knows.
final ValueNotifier<List<TopicResult>?> lastCheckin = ValueNotifier<List<TopicResult>?>(null);

void openPlanStep(BuildContext context, PlanStep s) {
  switch (s.open) {
    case PlanOpen.discountLesson:
      pushPortal(context, const DiscountLesson());
    case PlanOpen.waterLesson:
      pushPortal(context, const WaterLesson());
    case PlanOpen.discountPractice:
      pushPortal(
          context,
          PracticeQuestionScreen(
            questions: discountSet(5),
            titlePt: 'Meu plano · prática',
            titleEn: 'My plan · practice',
            subtitlePt: 'Descontos e preços',
            subtitleEn: 'Discounts and prices',
          ));
    case PlanOpen.waterPractice:
      pushPortal(
          context,
          PracticeQuestionScreen(
            questions: waterQuestions,
            titlePt: 'Meu plano · prática',
            titleEn: 'My plan · practice',
            subtitlePt: 'Para onde vai a água?',
            subtitleEn: 'Where does the water go?',
          ));
    case PlanOpen.enemLink:
      copyLink(context, enemUrl);
    case PlanOpen.notReady:
      portalNote(context, 'Esta aula ainda não está no app. Siga para a próxima etapa.',
          'This lesson is not in the app yet. Move on to the next step.');
  }
}

class PlanMaker extends StatefulWidget {
  const PlanMaker({super.key});

  @override
  State<PlanMaker> createState() => _PlanMakerState();
}

class _PlanMakerState extends State<PlanMaker> {
  PlanTopic topic = PlanTopic.percentages;
  PlanGoal goal = PlanGoal.school;
  int minutes = 15;
  int days = 3;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final checkin = lastCheckin.value;
    return PortalPage(
      gap: 13,
      actions: [
        PButton(context.tr('Montar meu plano', 'Build my plan'),
            key: const Key('plan-build'),
            icon: Ic.arrow,
            onTap: () => pushPortal(
                context,
                PlanView(
                    plan: buildPlan(
                  topic: topic,
                  goal: goal,
                  minutesPerDay: minutes,
                  daysPerWeek: days,
                  checkin: checkin,
                )))),
      ],
      children: [
        PageIntro(
          eyebrow: context.tr('MEU PLANO · 01 / 02', 'MY PLAN · 01 / 02'),
          title: context.tr('Monte seu plano de estudo', 'Build your study plan'),
          subtitle: context.tr('Você escolhe o tema, o tempo e os dias. O app organiza as aulas.',
              'You choose the topic, the time and the days. The app puts the lessons in order.'),
        ),
        Gap(9, [
          SectionTitle(context.tr('O que você quer estudar?', 'What do you want to study?')),
          ChipRow<PlanTopic>(
            gap: 6,
            options: PlanTopic.values,
            value: topic,
            label: (t) => switch (t) {
              PlanTopic.percentages => context.tr('Matemática · Porcentagens', 'Math · Percentages'),
              PlanTopic.water => context.tr('Ciências · Água', 'Science · Water'),
            },
            onChanged: (v) => setState(() => topic = v),
          ),
          SectionTitle(context.tr('Para quê?', 'What for?')),
          ChipRow<PlanGoal>(
            gap: 6,
            options: PlanGoal.values,
            value: goal,
            label: (g) => switch (g) {
              PlanGoal.school => context.tr('Prova da escola', 'School test'),
              PlanGoal.enem => 'ENEM',
              PlanGoal.own => context.tr('Aprender por conta', 'Learn on my own'),
            },
            onChanged: (v) => setState(() => goal = v),
          ),
          SectionTitle(context.tr('Quanto tempo por dia?', 'How much time a day?')),
          ChipRow<int>(
            gap: 6,
            options: const [10, 15, 20, 30],
            value: minutes,
            label: (v) => '$v min',
            onChanged: (v) => setState(() => minutes = v),
          ),
          SectionTitle(context.tr('Quantos dias por semana?', 'How many days a week?')),
          ChipRow<int>(
            gap: 6,
            options: const [2, 3, 5],
            value: days,
            label: (v) => context.tr('$v dias', '$v days'),
            onChanged: (v) => setState(() => days = v),
          ),
        ]),
        if (checkin != null && topic == PlanTopic.percentages)
          Note(
              context.tr('Seu diagnóstico entra no plano.', 'Your check-in is used in the plan.'),
              icon: Ic.check,
              small: true)
        else
          Tap(
            label: context.tr('Fazer o diagnóstico antes', 'Take the check-in first'),
            onTap: () => pushPortal(context, const CheckinStart()),
            child: Text(
                context.tr('Quer pular o que já sabe? Faça o diagnóstico antes.',
                    'Want to skip what you already know? Take the check-in first.'),
                style: ts(11, 15, b, p.accentText).copyWith(
                    decoration: TextDecoration.underline, decorationColor: p.accentText)),
          ),
        Note(
            context.tr('O plano é montado pelo app com as aulas das trilhas. Não é escrito por IA e fica só neste aparelho.',
                'The app builds the plan from the roadmap lessons. It is not written by AI and stays on this device.'),
            icon: Ic.lock,
            small: true),
      ],
    );
  }
}

class PlanView extends StatelessWidget {
  const PlanView({super.key, required this.plan, this.saved = false});
  final StudyPlan plan;
  final bool saved;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final total = plan.sessions.fold(0, (a, s) => a + s.minutes);
    final topic = switch (plan.topic) {
      PlanTopic.percentages => context.tr('Porcentagens', 'Percentages'),
      PlanTopic.water => context.tr('Água e evaporação', 'Water and evaporation'),
    };
    Widget session(int i, PlanSession s) {
      final done = saved && i < plan.done;
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: cardBox(p, 13, selected: saved && i == plan.done),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: done ? p.mint : p.accentSoft, borderRadius: BorderRadius.circular(9)),
            child: done
                ? const Fig(Ic.check, 15)
                : Text('${i + 1}', style: ts(12, 16, xb, p.accentText)),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text(
                        context.tr('Semana ${i ~/ plan.daysPerWeek + 1} · Dia ${i % plan.daysPerWeek + 1}',
                            'Week ${i ~/ plan.daysPerWeek + 1} · Day ${i % plan.daysPerWeek + 1}'),
                        style: ts(13, 17, b, p.text))),
                Text('${s.minutes} min', style: ts(10, 13, b, p.accentText)),
              ]),
              const SizedBox(height: 4),
              for (final step in s.steps)
                Tap(
                  key: Key('plan-step-${step.titleEn}'),
                  label: context.tr(step.titlePt, step.titleEn),
                  onTap: () => openPlanStep(context, step),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                        '${context.tr(step.kindPt, step.kindEn)} · ${context.tr(step.titlePt, step.titleEn)} · ${step.minutes} min'
                        '${step.inApp ? '' : context.tr(' (em breve)', ' (coming soon)')}',
                        style: ts(11, 15, md, step.inApp ? p.muted : p.muted.withValues(alpha: 0.6))),
                  ),
                ),
            ]),
          ),
        ]),
      );
    }

    return PortalPage(
      gap: 13,
      actions: [
        if (!saved)
          PButton(context.tr('Salvar meu plano', 'Save my plan'),
              key: const Key('plan-save'),
              icon: Ic.arrow,
              onTap: () {
                myPlan.value = plan;
                portalNote(context, 'Plano salvo neste aparelho.', 'Plan saved on this device.');
                // Back to where the learner started: past this screen and the maker.
                Navigator.of(context)
                  ..pop()
                  ..pop();
              })
        else ...[
          PButton(
              plan.done < plan.sessions.length
                  ? context.tr('Marcar dia ${plan.done + 1} como feito', 'Mark day ${plan.done + 1} as done')
                  : context.tr('Plano concluído!', 'Plan complete!'),
              key: const Key('plan-done'),
              icon: Ic.check,
              onTap: plan.done < plan.sessions.length
                  ? () {
                      plan.done++;
                      myPlan.value = null;
                      myPlan.value = plan;
                      Navigator.of(context).pop();
                    }
                  : null),
          PButton(context.tr('Fazer um plano novo', 'Make a new plan'),
              icon: Ic.routeMint,
              primary: false,
              onTap: () => Navigator.of(context)
                  .pushReplacement(MaterialPageRoute(builder: (_) => const PortalScope(child: PlanMaker())))),
        ],
      ],
      children: [
        PageIntro(
          eyebrow: saved
              ? context.tr('MEU PLANO', 'MY PLAN')
              : context.tr('MEU PLANO · 02 / 02', 'MY PLAN · 02 / 02'),
          title: topic,
          subtitle: context.tr(
              '${plan.sessions.length} dias de estudo · cerca de ${plan.weeks} semana${plan.weeks == 1 ? '' : 's'} · $total min no total',
              '${plan.sessions.length} study days · about ${plan.weeks} week${plan.weeks == 1 ? '' : 's'} · $total min in all'),
        ),
        if (saved) Segments(total: plan.sessions.length, done: plan.done),
        if (plan.skippedIntro)
          Note(
              context.tr('Você acertou porcentagens no diagnóstico, então o plano começa pelos descontos.',
                  'You got percentages right in the check-in, so the plan starts with discounts.'),
              icon: Ic.check,
              small: true),
        Gap(7, [for (var i = 0; i < plan.sessions.length; i++) session(i, plan.sessions[i])]),
        Note(
            context.tr('Toque numa atividade para abrir. Montado pelo app a partir das trilhas, sem IA. Mostre a alguém da família se quiser ajuda.',
                'Tap an activity to open it. Built by the app from the roadmaps, without AI. Show it to someone in your family if you want help.'),
            icon: Ic.infoNote,
            weight: md),
      ],
    );
  }
}
