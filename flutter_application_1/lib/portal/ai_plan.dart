// Lesson plan written by the AI server (server/app.py). If the server is not
// set, slow or down, the parent gets the built-in offline lesson instead.
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'account.dart' show currentKid;
import 'checkins.dart' show aiTopicFor;
import 'lessons.dart' show DiscountLesson;
import 'parent.dart';
import 'plan.dart' show helpTopics, lastCheckin;
import 'read_aloud.dart';
import 'ui.dart';

/// Address of the lesson-plan server, set at build time:
/// flutter run --dart-define=LESSON_SERVER=http://192.168.0.10:8787
/// Empty means the AI button is hidden. Not const, so tests can set it.
String lessonServer = const String.fromEnvironment('LESSON_SERVER');

/// A lesson topic the parent can pick. [pt] is also what the server receives.
class LessonTopic {
  const LessonTopic(this.pt, this.en);
  final String pt, en;
  bool get isPercentages => pt.toLowerCase() == 'porcentagens';
  @override
  bool operator ==(Object other) => other is LessonTopic && other.pt == pt;
  @override
  int get hashCode => pt.hashCode;
}

/// Math topics offered as chips. Any other topic can be typed. A topic only
/// gets a plan if the curriculum table has a skill for it in that grade band.
const lessonTopics = [
  LessonTopic('Porcentagens', 'Percentages'),
  LessonTopic('Frações', 'Fractions'),
  LessonTopic('Números decimais', 'Decimals'),
  LessonTopic('Área e perímetro', 'Area and perimeter'),
  LessonTopic('Equações', 'Equations'),
  LessonTopic('Medidas', 'Measurement'),
];

/// Augustos covers 6º ano to the 3ª série do Ensino Médio (the ENEM year).
/// Grades 10–12 are the 1ª, 2ª and 3ª série do Ensino Médio.
const lessonGrades = [6, 7, 8, 9, 10, 11, 12];

String gradeLabel(int g, bool english) {
  if (!english) return g <= 9 ? '$gº ano' : '${g - 9}ª série do Ensino Médio';
  final suffix = switch (g) { 1 => 'st', 2 => 'nd', 3 => 'rd', _ => 'th' };
  return '$g$suffix grade';
}

/// Short chip label: 6º … 9º, then 1ª EM … 3ª EM (6th … 12th in English).
String gradeChip(int g, bool english) {
  if (english) return gradeLabel(g, true).split(' ').first;
  return g <= 9 ? '$gº' : '${g - 9}ª EM';
}

/// Usual age band for a school year in Brazil (1º ano starts at about 6).
String ageBand(int grade) {
  final age = grade + 5;
  if (age <= 6) return '4–6';
  if (age <= 10) return '7–10';
  if (age <= 13) return '11–13';
  return '14–17';
}

class AiStep {
  const AiStep(this.title, this.minutes, this.body);
  final String title, body;
  final int minutes;
}

class AiSource {
  const AiSource(this.code, this.source, this.year);
  final String code, source;
  final int year;
}

class AiPlan {
  const AiPlan({
    required this.title,
    required this.objective,
    required this.steps,
    required this.homeActivity,
    required this.questions,
    required this.sources,
    required this.sourcesVerified,
    required this.label,
  });
  final String title, objective, homeActivity, label;
  final List<AiStep> steps;
  final List<(String, String)> questions;
  final List<AiSource> sources;
  final bool sourcesVerified;

  factory AiPlan.fromJson(Map<String, dynamic> j) => AiPlan(
        title: j['title'] as String,
        objective: j['objective'] as String,
        homeActivity: j['home_activity'] as String,
        label: j['label'] as String,
        sourcesVerified: j['sources_verified'] == true,
        steps: [
          for (final s in j['steps'] as List)
            AiStep(s['title'] as String, (s['minutes'] as num).toInt(), s['body'] as String)
        ],
        questions: [
          for (final q in j['check_questions'] as List)
            (q['question'] as String, q['answer'] as String)
        ],
        sources: [
          for (final s in j['sources'] as List)
            AiSource(s['code'] as String, s['source'] as String, (s['year'] as num).toInt())
        ],
      );
}

/// Asks the server for a plan. Throws on any failure; the caller falls back.
/// Sends no name or personal data: only subject, topic, grade, time and language.
Future<AiPlan> fetchAiPlan({
  required String topic,
  required int grade,
  String subject = 'matematica',
  required int minutes,
  required bool english,
  String audience = 'parent',
  http.Client? client,
}) async {
  final c = client ?? http.Client();
  try {
    final res = await c
        .post(
          Uri.parse('$lessonServer/lesson-plan'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'subject': subject,
            'topic': topic,
            'grade': grade,
            'minutes': minutes,
            'audience': audience,
            'lang': english ? 'en' : 'pt',
          }),
        )
        .timeout(const Duration(seconds: 90));
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    if (res.statusCode != 200) {
      throw AiPlanError(body['error'] as String? ?? 'http_${res.statusCode}',
          body['message'] as String? ?? '');
    }
    return AiPlan.fromJson(body);
  } finally {
    if (client == null) c.close();
  }
}

class AiPlanError implements Exception {
  AiPlanError(this.code, this.message);
  final String code, message;
  @override
  String toString() => 'AiPlanError($code): $message';
}

class AiLesson extends StatefulWidget {
  const AiLesson({
    super.key,
    required this.minutes,
    this.grade = 7,
    this.topic = const LessonTopic('Porcentagens', 'Percentages'),
    this.audience = 'parent',
    this.load,
  });
  final int minutes, grade;
  final LessonTopic topic;

  /// 'parent' (teach at home) or 'student' (study alone).
  final String audience;

  /// For tests: replaces the network call.
  final Future<AiPlan> Function(bool english)? load;

  @override
  State<AiLesson> createState() => _AiLessonState();
}

class _AiLessonState extends State<AiLesson> {
  Future<AiPlan>? plan;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    plan ??= (widget.load ??
        (en) => fetchAiPlan(
            topic: widget.topic.pt.toLowerCase(),
            grade: widget.grade,
            minutes: widget.minutes,
            audience: widget.audience,
            english: en))(context.en);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AiPlan>(
      future: plan,
      builder: (context, snap) {
        if (snap.hasData) return _planView(context, snap.data!);
        if (snap.hasError) return _fallback(context, snap.error);
        return _loading(context);
      },
    );
  }

  Widget _loading(BuildContext context) => PortalPage(
        gap: 13,
        children: [
          PageIntro(
            eyebrow: context.tr('AULA COM IA', 'AI LESSON'),
            title: context.tr('Preparando a aula…', 'Preparing the lesson…'),
            subtitle: context.tr('Isso pode levar até um minuto.', 'This can take up to a minute.'),
          ),
          const Center(child: CircularProgressIndicator(key: Key('ai-loading'))),
        ],
      );

  /// Other topics to offer: the check-in's weak areas first, then the rest.
  List<(LessonTopic, bool)> _otherTopics() {
    final weak = <LessonTopic>[];
    for (final area in helpTopics(currentKid()?.results ?? lastCheckin.value)) {
      final t = aiTopicFor(area);
      if (t != null && t != widget.topic && !weak.contains(t)) weak.add(t);
    }
    return [
      for (final t in weak) (t, true),
      for (final t in lessonTopics)
        if (t != widget.topic && !weak.contains(t)) (t, false),
    ];
  }

  Widget _fallback(BuildContext context, Object? error) {
    final notCovered = error is AiPlanError && error.code == 'topic_not_covered';
    final topic = context.tr(widget.topic.pt, widget.topic.en);
    final grade = gradeLabel(widget.grade, context.en);
    final student = widget.audience == 'student';
    return PortalPage(
      gap: 13,
      actions: [
        PButton(
            widget.topic.isPercentages || student
                ? context.tr('Fazer a aula sem internet', 'Do the offline lesson')
                : context.tr('Aula de porcentagens sem internet', 'Offline percentages lesson'),
            key: const Key('ai-offline'),
            icon: notCovered ? Ic.clockMint : Ic.arrow,
            primary: !notCovered,
            onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (_) => PortalScope(
                    child: student ? const DiscountLesson() : HomeLesson(minutes: widget.minutes))))),
      ],
      children: [
        PageIntro(
          eyebrow: context.tr('AULA COM IA', 'AI LESSON'),
          title: notCovered
              ? context.tr('Ainda não temos aula de $topic.', 'No $topic lesson yet.')
              : context.tr('A IA não respondeu agora.', 'The AI didn’t answer right now.'),
          subtitle: notCovered
              ? context.tr('Ainda estamos montando essas aulas para o $grade. Escolha outro tema abaixo ou faça a aula sem internet.',
                  'We’re still building these lessons for $grade. Pick another topic below, or do the offline lesson.')
              : context.tr('Tente de novo mais tarde. A aula sem internet funciona agora.',
                  'Try again later. The offline lesson works right now.'),
        ),
        if (notCovered)
          Gap(7, [
            SectionTitle(context.tr('Escolha outro tema', 'Pick another topic')),
            for (final (t, weak) in _otherTopics())
              ListCard(
                key: Key('ai-other-${t.pt}'),
                icon: weak ? Ic.starSmall : Ic.book19,
                iconSize: weak ? 15 : 19,
                title: context.tr(t.pt, t.en),
                subtitle: weak
                    ? context.tr('Seu ponto de partida mostrou que vale treinar', 'Your starting point shows this needs practice')
                    : context.tr('Aula com IA · ${widget.minutes} min', 'AI lesson · ${widget.minutes} min'),
                onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(
                    builder: (_) => PortalScope(
                        child: AiLesson(
                            minutes: widget.minutes,
                            grade: widget.grade,
                            topic: t,
                            audience: widget.audience)))),
              ),
          ]),
      ],
    );
  }

  Widget _planView(BuildContext context, AiPlan plan) {
    final p = context.pal;
    return PortalPage(
      gap: 13,
      actions: [
        PButton(context.tr('Ajustar tempo ou tema', 'Change time or topic'),
            icon: Ic.clockMint, primary: false, onTap: () => Navigator.of(context).maybePop()),
      ],
      children: [
        PageIntro(
          eyebrow: context.tr('AULA COM IA', 'AI LESSON'),
          title: plan.title,
          subtitle: plan.objective,
        ),
        Note(plan.label, key: const Key('ai-label'), icon: Ic.infoNote, warn: true, small: true),
        Gap(7, [
          for (final (i, s) in plan.steps.indexed)
            LessonStep(n: i + 1, title: s.title, minutes: s.minutes, body: s.body),
        ]),
        Note(context.tr('Em casa: ${plan.homeActivity}', 'At home: ${plan.homeActivity}'),
            icon: Ic.starSmall, small: true),
        if (plan.questions.isNotEmpty)
          Gap(5, [
            SectionTitle(context.tr('Para conferir', 'Quick check')),
            for (final (i, (q, a)) in plan.questions.indexed)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: Text('• $q  →  $a', style: ts(11, 15, md, p.text))),
                const SizedBox(width: 6),
                ReadAloud(context.tr('$q Resposta: $a', '$q Answer: $a'),
                    key: Key('read-check-$i')),
              ]),
          ]),
        Text(
          context.tr('Base: ', 'Based on: ') +
              plan.sources.map((s) => '${s.source} ${s.code} (${s.year})').join(', ') +
              (plan.sourcesVerified
                  ? ''
                  : context.tr(' · texto ainda em revisão', ' · wording still being checked')),
          key: const Key('ai-sources'),
          style: ts(10, 13, md, p.muted),
        ),
      ],
    );
  }
}
