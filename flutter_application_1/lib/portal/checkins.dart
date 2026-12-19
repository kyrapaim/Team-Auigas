// Ungraded subject check-in: choose a subject, answer up to 5 questions
// with an optional confidence rating, then see where to start.
// Figma section "Subject check-ins" (node 37:2).
import 'package:material_ui/material_ui.dart';

import 'lessons.dart';
import 'plan.dart';
import 'ui.dart';

enum Topic { fractions, percentages, offers }

enum Confidence { guessed, somewhat, very }

class CheckinItem {
  const CheckinItem(this.topic, this.askPt, this.askEn, this.options, this.answer);
  final Topic topic;
  final String askPt, askEn;
  final List<String> options;
  final int answer;
}

/// Math check-in. The first question is the one in the design.
const mathCheckin = [
  CheckinItem(Topic.percentages, 'Quanto é 10% de R\$ 40?', 'What is 10% of R\$40?',
      ['R\$ 2', 'R\$ 4', 'R\$ 10'], 1),
  CheckinItem(Topic.fractions, 'Quanto é 1/2 de 30?', 'What is 1/2 of 30?',
      ['10', '15', '20'], 1),
  CheckinItem(Topic.percentages, 'Quanto é 25% de R\$ 80?', 'What is 25% of R\$80?',
      ['R\$ 20', 'R\$ 25', 'R\$ 40'], 0),
  CheckinItem(Topic.fractions, 'Qual fração é a maior?', 'Which fraction is the largest?',
      ['1/4', '1/3', '1/2'], 2),
  CheckinItem(
      Topic.offers,
      'Oferta A: R\$ 50 com 10% de desconto. Oferta B: R\$ 48. Qual sai mais barato?',
      'Offer A: R\$50 with 10% off. Offer B: R\$48. Which costs less?',
      ['A', 'B', 'Iguais · Same'],
      0),
];

class CheckinAnswer {
  const CheckinAnswer({this.choice, this.confidence});
  final int? choice; // null means skipped
  final Confidence? confidence;
}

class CheckinStart extends StatefulWidget {
  const CheckinStart({super.key});

  @override
  State<CheckinStart> createState() => _CheckinStartState();
}

class _CheckinStartState extends State<CheckinStart> {
  int subject = 0;

  @override
  Widget build(BuildContext context) {
    final subjects = [
      (context.tr('Matemática', 'Math'),
          context.tr('Frações, porcentagens e problemas com preços', 'Fractions, percentages and price problems')),
      (context.tr('Ciências', 'Science'),
          context.tr('Estados da água e mudanças de estado', 'States of water and changes of state')),
      (context.tr('Português', 'Portuguese'),
          context.tr('Ideia principal e evidências em textos', 'Main idea and evidence in texts')),
    ];
    return PortalPage(
      darkBack: true,
      gap: 14,
      actions: [
        PButton(context.tr('Começar diagnóstico', 'Start check-in'),
            key: const Key('checkin-start'),
            icon: Ic.arrow,
            vertical: 11,
            onTap: () {
              if (subject != 0) {
                portalNote(context, 'Nesta versão, só Matemática tem diagnóstico.',
                    'In this version, only Math has a check-in.');
                return;
              }
              pushPortal(context, const CheckinQuestion());
            }),
        PButton(context.tr('Ir direto para as trilhas', 'Go straight to roadmaps'),
            icon: Ic.bookMint,
            primary: false,
            vertical: 11,
            onTap: () => pushPortal(context, const RoadmapsScreen())),
      ],
      children: [
        PageIntro(
          eyebrow: context.tr('DIAGNÓSTICO SEM NOTA', 'UNGRADED CHECK-IN'),
          title: context.tr('Encontre seu ponto de partida', 'Find your starting point'),
          subtitle: context.tr('Mostre o que já sabe e como se sente na matéria.',
              'Show what you know and how comfortable you feel.'),
          eagle: Ic.eagleCheckin,
          eagleSize: 87,
          titleSize: 26,
        ),
        LevelRow(
          label: context.tr('Nível', 'Level'),
          value: context.tr('7º ano · Fundamental', '7th grade · Middle school'),
          padding: 10,
          radius: 12,
        ),
        Gap(6, [
          SectionTitle(context.tr('Escolha a matéria', 'Choose a subject')),
          for (var i = 0; i < subjects.length; i++)
            RadioCard(
              key: Key('checkin-subject-$i'),
              title: subjects[i].$1,
              subtitle: subjects[i].$2,
              selected: subject == i,
              onTap: () => setState(() => subject = i),
            ),
        ]),
        Note(
            context.tr('5 questões rápidas, cerca de 5 min, sem cronômetro. Você pode pular qualquer questão.',
                '5 quick questions, about 5 min, no timer. You can skip any question.'),
            icon: Ic.clockNote,
            weight: md),
      ],
    );
  }
}

class CheckinQuestion extends StatefulWidget {
  const CheckinQuestion({super.key, this.items = mathCheckin});
  final List<CheckinItem> items;

  @override
  State<CheckinQuestion> createState() => _CheckinQuestionState();
}

class _CheckinQuestionState extends State<CheckinQuestion> {
  final answers = <CheckinAnswer>[];
  int? choice;
  Confidence? confidence;

  int get index => answers.length;
  CheckinItem get item => widget.items[index];

  void _advance({required bool skip}) {
    if (!skip && choice == null) {
      portalNote(context, 'Escolha uma resposta ou pule a questão.',
          'Pick an answer or skip the question.');
      return;
    }
    answers.add(skip
        ? const CheckinAnswer()
        : CheckinAnswer(choice: choice, confidence: confidence));
    if (answers.length == widget.items.length) {
      lastCheckin.value = summarize(widget.items, answers);
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => PortalScope(
              child: CheckinResults(items: widget.items, answers: List.of(answers)))));
      return;
    }
    setState(() {
      choice = null;
      confidence = null;
    });
  }

  String _topic(Topic t) => switch (t) {
        Topic.fractions => context.tr('FRAÇÕES', 'FRACTIONS'),
        Topic.percentages => context.tr('PORCENTAGENS', 'PERCENTAGES'),
        Topic.offers => context.tr('COMPARAR OFERTAS', 'COMPARING OFFERS'),
      };

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final total = widget.items.length;
    final levels = {
      Confidence.guessed: context.tr('Chutei', 'I guessed'),
      Confidence.somewhat: context.tr('Um pouco', 'Somewhat sure'),
      Confidence.very: context.tr('Bem segura', 'Very sure'),
    };
    return PortalPage(
      darkBack: true,
      gap: 14,
      actions: [
        PButton(
            index + 1 == total
                ? context.tr('Ver meu ponto de partida', 'See my starting point')
                : context.tr('Próxima questão', 'Next question'),
            key: const Key('checkin-next'),
            icon: Ic.arrow,
            vertical: 11,
            onTap: () => _advance(skip: false)),
        PButton(context.tr('Não sei · pular questão', 'Not sure · skip question'),
            key: const Key('checkin-skip'),
            icon: Ic.skip,
            primary: false,
            vertical: 11,
            onTap: () => _advance(skip: true)),
      ],
      children: [
        PageIntro(
          eyebrow: context.tr('DIAGNÓSTICO · MATEMÁTICA', 'CHECK-IN · MATH'),
          title: context.tr('O que você já sabe?', 'What do you know so far?'),
          subtitle: context.tr('Responda do seu jeito. Não vale nota.',
              'Do your best. This isn’t graded.'),
          titleSize: 26,
        ),
        Row(children: [
          Expanded(
              child: Text(
                  context.tr('Questão ${index + 1} de $total', 'Question ${index + 1} of $total'),
                  style: ts(12, 16, b, p.accentText))),
          Text(context.tr('7º ano', '7th grade'), style: ts(11, 15, b, p.accentText)),
        ]),
        Segments(total: total, done: index + 1),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: p.accentSoft, borderRadius: BorderRadius.circular(15)),
          child: Gap(5, [
            Text(_topic(item.topic), style: ts(9, 12, xb, p.accentText)),
            Text(context.tr(item.askPt, item.askEn), style: ts(19, 25, xb, p.text)),
          ]),
        ),
        Gap(6, [
          for (var i = 0; i < item.options.length; i++)
            RadioCard(
              key: Key('checkin-choice-$i'),
              title: item.options[i],
              selected: choice == i,
              onTap: () => setState(() => choice = i),
            ),
        ]),
        Gap(6, [
          SectionTitle(context.tr('Quão segura foi sua resposta?', 'How sure were you?')),
          Text(
              context.tr('Opcional · uma resposta certa ainda pode parecer difícil.',
                  'Optional · a correct answer can still feel hard.'),
              style: ts(11, 15, md, p.muted)),
          Wrap(spacing: 5, runSpacing: 5, children: [
            for (final c in Confidence.values)
              _ConfidenceChip(
                label: levels[c]!,
                selected: confidence == c,
                onTap: () => setState(() => confidence = confidence == c ? null : c),
              ),
          ]),
        ]),
      ],
    );
  }
}

class _ConfidenceChip extends StatelessWidget {
  const _ConfidenceChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Tap(
      label: label,
      selected: selected,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? p.accent : p.card,
          borderRadius: BorderRadius.circular(9),
          border: selected ? null : Border.all(color: p.border),
        ),
        child: Text(label, style: ts(11, 15, b, selected ? p.onPrimary : p.text)),
      ),
    );
  }
}

/// What the answers show for one topic.
class TopicResult {
  TopicResult(this.topic);
  final Topic topic;
  int asked = 0, answered = 0, right = 0;
  final confidences = <Confidence>{};

  bool get skippedAll => answered == 0;
}

List<TopicResult> summarize(List<CheckinItem> items, List<CheckinAnswer> answers) {
  final byTopic = {for (final t in Topic.values) t: TopicResult(t)};
  for (var i = 0; i < answers.length; i++) {
    final r = byTopic[items[i].topic]!;
    final a = answers[i];
    r.asked++;
    if (a.choice == null) continue;
    r.answered++;
    if (a.choice == items[i].answer) r.right++;
    if (a.confidence != null) r.confidences.add(a.confidence!);
  }
  return byTopic.values.where((r) => r.asked > 0).toList();
}

class CheckinResults extends StatelessWidget {
  const CheckinResults({super.key, required this.items, required this.answers});
  final List<CheckinItem> items;
  final List<CheckinAnswer> answers;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final results = summarize(items, answers);
    final answered = answers.where((a) => a.choice != null).length;
    final right = [
      for (var i = 0; i < answers.length; i++)
        if (answers[i].choice == items[i].answer) i
    ].length;
    final skipped = answers.length - answered;

    String name(Topic t) => switch (t) {
          Topic.fractions => context.tr('Frações simples', 'Simple fractions'),
          Topic.percentages => context.tr('Porcentagens', 'Percentages'),
          Topic.offers => context.tr('Comparar ofertas', 'Comparing offers'),
        };
    String feeling(TopicResult r) {
      if (r.confidences.isEmpty) return context.tr('sem resposta de confiança.', 'no confidence given.');
      if (r.confidences.length > 1) return context.tr('confiança variou.', 'confidence varied.');
      return switch (r.confidences.first) {
        Confidence.very => context.tr('você se sentiu segura.', 'you felt sure.'),
        Confidence.somewhat => context.tr('você se sentiu um pouco segura.', 'you felt somewhat sure.'),
        Confidence.guessed => context.tr('você chutou.', 'you guessed.'),
      };
    }

    Widget row(TopicResult r) {
      final String icon;
      final Color tile;
      final String line;
      if (r.skippedAll) {
        icon = Ic.info;
        tile = p.warn;
        line = context.tr('Questão pulada · ainda sem indicação.',
            'Question skipped · not enough evidence yet.');
      } else {
        final all = r.right == r.answered;
        icon = all ? Ic.check16 : Ic.signal16;
        tile = all ? p.mint : p.accentSoft;
        line = context.tr('${r.right} de ${r.answered} certas · ${feeling(r)}',
            '${r.right} of ${r.answered} correct · ${feeling(r)}');
      }
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: cardBox(p, 12),
        child: Row(children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: tile, borderRadius: BorderRadius.circular(10)),
            child: Fig(icon, 16),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name(r.topic), style: ts(12, 16, b, p.text)),
              const SizedBox(height: 2),
              Text(line, style: ts(10, 13, md, p.muted)),
            ]),
          ),
        ]),
      );
    }

    return PortalPage(
      darkBack: true,
      gap: 14,
      actions: [
        PButton(context.tr('Abrir aula sugerida', 'Open suggested lesson'),
            key: const Key('checkin-lesson'),
            icon: Ic.arrow,
            vertical: 11,
            onTap: () => pushPortal(context, const DiscountLesson())),
        PButton(context.tr('Ver trilha completa', 'View full roadmap'),
            icon: Ic.bookMint,
            primary: false,
            vertical: 11,
            onTap: () => pushPortal(context, const MathRoadmap())),
      ],
      children: [
        PageIntro(
          eyebrow: context.tr('SEU PONTO DE PARTIDA', 'YOUR STARTING POINT'),
          title: context.tr('Vamos pelo próximo passo', 'Here’s where to start'),
          subtitle: context.tr('Uma amostra do seu momento, não uma nota ou uma avaliação completa.',
              'A snapshot of where you are, not a grade or a full assessment.'),
          titleSize: 26,
        ),
        Row(children: [
          Expanded(
              child: Metric(context.tr('$right de $answered', '$right of $answered'),
                  context.tr('Acertos nas respondidas', 'Correct among answered'),
                  padding: const EdgeInsets.all(9))),
          const SizedBox(width: 7),
          Expanded(
              child: Metric('$skipped',
                  skipped == 1
                      ? context.tr('Questão pulada', 'Question skipped')
                      : context.tr('Questões puladas', 'Questions skipped'),
                  padding: const EdgeInsets.all(9))),
        ]),
        Gap(6, [
          SectionTitle(context.tr('O que suas respostas mostram', 'What your answers show')),
          for (final r in results) row(r),
        ]),
        InfoCard(
          eyebrow: context.tr('AULA SUGERIDA', 'SUGGESTED NEXT LESSON'),
          padding: 11,
          radius: 14,
          children: [
            Text(context.tr('Descontos e preços · 15 min', 'Discounts and prices · 15 min'),
                style: ts(15, 20, xb, p.text)),
            Text(
                context.tr('Comece com um exemplo guiado e depois tente calcular um desconto sem ajuda.',
                    'Start with a worked example, then calculate a discount on your own.'),
                style: ts(11, 15, md, p.muted)),
          ],
        ),
        Note(
            context.tr('Questões puladas não contam como erro. Você pode escolher outra aula.',
                'Skipped questions aren’t counted as wrong. You can choose a different lesson.'),
            icon: Ic.infoNote,
            weight: md),
      ],
    );
  }
}
