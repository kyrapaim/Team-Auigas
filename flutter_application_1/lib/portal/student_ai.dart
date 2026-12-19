// "Crie sua aula com IA": a student picks the topic, time and grade, and the
// lesson server (server/app.py) writes a lesson grounded in BNCC skills.
// Topics are chips only, no free text, so requests stay on the curriculum.
// Only topic, grade, minutes and language are sent. No name, no results.
import 'package:material_ui/material_ui.dart';

import 'account.dart';
import 'ai_plan.dart';
import 'checkins.dart';
import 'plan.dart';
import 'ui.dart';

class StudentAiLesson extends StatefulWidget {
  const StudentAiLesson({super.key});

  @override
  State<StudentAiLesson> createState() => _StudentAiLessonState();
}

class _StudentAiLessonState extends State<StudentAiLesson> {
  late LessonTopic topic;
  int minutes = 15;
  int grade = currentGrade();
  bool pickGrade = false;

  /// Topics the check-in said need help, worst first, as lesson topics.
  List<LessonTopic> get suggested {
    final out = <LessonTopic>[];
    for (final area in helpTopics(lastCheckin.value)) {
      final t = aiTopicFor(area);
      if (t != null && !out.contains(t)) out.add(t);
    }
    return out;
  }

  @override
  void initState() {
    super.initState();
    final s = suggested;
    topic = s.isNotEmpty ? s.first : lessonTopics.first;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = suggested;
    final options = [...s, ...lessonTopics.where((t) => !s.contains(t))];
    return PortalPage(
      gap: 13,
      actions: [
        PButton(context.tr('Criar minha aula', 'Make my lesson'),
            key: const Key('student-ai-generate'),
            icon: Ic.arrow,
            onTap: () => pushPortal(
                context, AiLesson(minutes: minutes, grade: grade, topic: topic, audience: 'student'))),
      ],
      children: [
        PageIntro(
          eyebrow: context.tr('AULA COM IA', 'AI LESSON'),
          title: context.tr('Crie sua aula', 'Make your own lesson'),
          subtitle: context.tr('Você escolhe o tema e o tempo. A IA escreve a aula com base na BNCC.',
              'You choose the topic and the time. The AI writes the lesson from the BNCC.'),
        ),
        Gap(9, [
          SectionTitle(context.tr('O que você quer aprender?', 'What do you want to learn?')),
          ChipRow<LessonTopic>(
            key: const Key('student-ai-topics'),
            gap: 6,
            options: options,
            value: topic,
            label: (t) => context.tr(t.pt, t.en) + (s.contains(t) ? ' ★' : ''),
            onChanged: (v) => setState(() => topic = v),
          ),
          if (s.isNotEmpty)
            Text(
                context.tr('★ Seu ponto de partida mostrou que vale reforçar.',
                    '★ Your starting point showed this needs work.'),
                style: ts(10, 13, md, p.muted)),
          SectionTitle(context.tr('Quanto tempo?', 'How much time?')),
          ChipRow<int>(
            gap: 6,
            options: const [10, 15, 20, 30],
            value: minutes,
            label: (v) => '$v min',
            onChanged: (v) => setState(() => minutes = v),
          ),
          SectionTitle(context.tr('Sua série', 'Your grade')),
          FieldCard(
            key: const Key('student-ai-grade'),
            label: context.tr('Série', 'Grade'),
            value: gradeLabel(grade, context.en),
            icon: Ic.rightParent,
            onTap: () => setState(() => pickGrade = !pickGrade),
          ),
          if (pickGrade)
            ChipRow<int>(
              gap: 6,
              options: lessonGrades,
              value: grade,
              label: (g) => gradeChip(g, context.en),
              onChanged: (g) => setState(() {
                grade = g;
                pickGrade = false;
              }),
            ),
        ]),
        Note(
            context.tr(
                'Só o tema, a série e o tempo vão para a IA. Nada sobre você. A IA pode errar: confira com seu professor.',
                'Only the topic, grade and time go to the AI. Nothing about you. The AI can make mistakes: check with your teacher.'),
            icon: Ic.lock,
            small: true),
      ],
    );
  }
}
