// Learning roadmaps, the math roadmap and two lessons. Figma section
// "Student lessons & roadmaps" (node 35:2784).
import 'package:material_ui/material_ui.dart';

import 'checkins.dart';
import 'questions.dart';
import 'student.dart';
import 'ui.dart';

class RoadmapsScreen extends StatelessWidget {
  const RoadmapsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return PortalPage(
      darkBack: true,
      gap: 13,
      actions: [
        PButton(context.tr('Continuar matemática', 'Continue math'),
            key: const Key('roadmaps-continue'),
            icon: Ic.arrow,
            vertical: 11,
            onTap: () => pushPortal(context, const MathRoadmap())),
        PButton(context.tr('Fazer um diagnóstico rápido', 'Try a quick check-in'),
            icon: Ic.signalMint,
            primary: false,
            vertical: 11,
            onTap: () => pushPortal(context, const CheckinStart())),
      ],
      children: [
        PageIntro(
          eyebrow: context.tr('TRILHAS DE ESTUDO', 'LEARNING ROADMAPS'),
          title: context.tr('O que você quer aprender?', 'What would you like to learn?'),
          subtitle: context.tr('Siga uma sequência curta e veja o que vem depois.',
              'Follow a short sequence and see what comes next.'),
          eagle: Ic.eagleRoadmap,
          eagleSize: 92,
          titleSize: 26,
        ),
        LevelRow(
          label: context.tr('Seu nível', 'Your level'),
          value: context.tr('7º ano · Fundamental', '7th grade · Middle school'),
        ),
        Gap(7, [
          SectionTitle(context.tr('Escolha uma matéria', 'Choose a subject')),
          ListCard(
            key: const Key('roadmap-math'),
            icon: Ic.math,
            title: context.tr('Matemática', 'Math'),
            subtitle: context.tr('Porcentagens · 1 de 4 aulas concluída',
                'Percentages · 1 of 4 lessons complete'),
            onTap: () => pushPortal(context, const MathRoadmap()),
          ),
          ListCard(
            icon: Ic.science,
            tileColor: p.mint,
            title: context.tr('Ciências', 'Science'),
            subtitle: context.tr('Transformações da água · 3 aulas', 'Changes in water · 3 lessons'),
            onTap: () => pushPortal(context, const WaterLesson()),
          ),
          ListCard(
            icon: Ic.bookRoadmap,
            tileColor: p.warn,
            title: context.tr('Português', 'Portuguese'),
            subtitle: context.tr('Ideia principal e evidências · 3 aulas',
                'Main idea and evidence · 3 lessons'),
            onTap: () => portalNote(context, 'As aulas de Português ainda não estão prontas.',
                'The Portuguese lessons are not built yet.'),
          ),
        ]),
        InfoCard(
          eyebrow: context.tr('SUA PRÓXIMA AULA', 'YOUR NEXT LESSON'),
          children: [
            Text(context.tr('Descontos e preços · 15 min', 'Discounts and prices · 15 min'),
                style: ts(13, 17, b, p.text)),
          ],
        ),
      ],
    );
  }
}

class MathRoadmap extends StatelessWidget {
  const MathRoadmap({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    Widget step(Widget badge, Color badgeBg, String title, String sub,
            {bool current = false, VoidCallback? onTap}) =>
        Tap(
          label: title,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: cardBox(p, 13, selected: current),
            child: Row(children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: badgeBg, borderRadius: BorderRadius.circular(9)),
                child: badge,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: ts(12, 16, b, p.text)),
                  const SizedBox(height: 2),
                  Text(sub, style: ts(10, 13, md, p.muted)),
                ]),
              ),
              if (current) ...[const SizedBox(width: 8), const Fig(Ic.arrowPurple, 15)],
            ]),
          ),
        );
    Text n(String s, Color c) => Text(s, style: ts(12, 16, xb, c));
    return PortalPage(
      darkBack: true,
      gap: 13,
      actions: [
        PButton(context.tr('Abrir aula: descontos e preços', 'Open lesson: discounts and prices'),
            key: const Key('roadmap-open'),
            icon: Ic.arrow,
            vertical: 11,
            onTap: () => pushPortal(context, const DiscountLesson())),
        PButton(context.tr('Ver aula de Ciências', 'See science lesson'),
            icon: Ic.scienceButton,
            primary: false,
            vertical: 11,
            onTap: () => pushPortal(context, const WaterLesson())),
      ],
      children: [
        PageIntro(
          eyebrow: context.tr('MATEMÁTICA · 7º ANO', 'MATH · 7TH GRADE'),
          title: context.tr('Porcentagens no dia a dia', 'Percentages in everyday life'),
          subtitle: context.tr('Da ideia de “por cem” até comparar preços em situações reais.',
              'From “per hundred” to comparing prices in everyday situations.'),
          titleSize: 26,
        ),
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
              color: p.accentSoft, borderRadius: BorderRadius.circular(14)),
          child: Gap(7, [
            Row(children: [
              Expanded(
                  child: Text(context.tr('Seu progresso', 'Your progress'),
                      style: ts(13, 17, b, p.text))),
              Text(context.tr('1 de 4 concluída', '1 of 4 complete'),
                  style: ts(11, 15, b, p.accentText)),
            ]),
            Segments(total: 4, done: 1, rest: p.card),
          ]),
        ),
        SectionTitle(context.tr('Sua sequência', 'Your lesson sequence')),
        Gap(6, [
          step(const Fig(Ic.check, 15), p.mint, context.tr('O que significa 10%?', 'What does 10% mean?'),
              context.tr('Concluída · 8 min', 'Complete · 8 min')),
          step(n('2', p.onPrimary), p.accent, context.tr('Descontos e preços', 'Discounts and prices'),
              context.tr('Próxima aula · 15 min', 'Next lesson · 15 min'),
              current: true, onTap: () => pushPortal(context, const DiscountLesson())),
          step(n('3', p.accentText), p.accentSoft, context.tr('Compare duas ofertas', 'Compare two offers'),
              context.tr('Aula 3 · 12 min', 'Lesson 3 · 12 min')),
          step(n('4', p.accentText), p.accentSoft, context.tr('Revisão: 5 questões', 'Review: 5 questions'),
              context.tr('Aula 4 · 10 min', 'Lesson 4 · 10 min')),
        ]),
        InfoCard(
          eyebrow: context.tr('CIÊNCIAS · OUTRA TRILHA', 'SCIENCE · ANOTHER ROADMAP'),
          mint: true,
          radius: 13,
          children: [
            Text(
                context.tr('Estados da água → evaporação → ciclo da água',
                    'States of water → evaporation → the water cycle'),
                style: ts(11, 15, md, p.text)),
          ],
        ),
      ],
    );
  }
}

class _Resource {
  const _Resource(this.icon, this.tile, this.eyebrowPt, this.eyebrowEn, this.titlePt,
      this.titleEn, this.subPt, this.subEn, this.kind);
  final String icon;
  final int tile; // 0 purple, 1 warning, 2 mint
  final String eyebrowPt, eyebrowEn, titlePt, titleEn, subPt, subEn;
  final int kind; // 0 read, 1 watch, 2 try, 3 practice
}

/// Shared layout of the two lesson screens.
class _Lesson extends StatelessWidget {
  const _Lesson({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.goal,
    required this.resources,
    required this.boxTitle,
    required this.boxText,
    required this.primary,
    required this.onPrimary,
    required this.onResource,
  });

  final String eyebrow, title, subtitle, time, goal, boxTitle, boxText, primary;
  final List<_Resource> resources;
  final VoidCallback onPrimary;
  final void Function(_Resource) onResource;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final tiles = [p.accentSoft, p.warn, p.mint];
    final eyebrowColors = [p.accentText, p.warnText, p.mintText];
    return PortalPage(
      darkBack: true,
      gap: 13,
      actions: [
        PButton(primary, key: const Key('lesson-primary'), icon: Ic.arrow, vertical: 11, onTap: onPrimary),
        PButton(context.tr('Voltar à trilha', 'Back to roadmap'),
            icon: Ic.routeMint,
            primary: false,
            vertical: 11,
            onTap: () => Navigator.of(context).maybePop()),
      ],
      children: [
        PageIntro(eyebrow: eyebrow, title: title, subtitle: subtitle, titleSize: 26),
        Wrap(spacing: 6, children: [
          PChip(time, selected: true, small: true),
          PChip(context.tr('No seu ritmo', 'Self-paced'), selected: false, small: true),
        ]),
        InfoCard(
          eyebrow: context.tr('AO FINAL, VOCÊ CONSEGUE…', 'BY THE END, YOU CAN…'),
          gap: 4,
          children: [Text(goal, style: ts(12, 16, sb, p.text))],
        ),
        Gap(6, [
          SectionTitle(context.tr('Seu plano de aula', 'Your lesson plan')),
          for (final r in resources)
            ListCard(
              icon: r.icon,
              iconSize: 17,
              tile: 33,
              tileColor: tiles[r.tile],
              radius: 12,
              padding: 8,
              gap: 8,
              eyebrow: context.tr(r.eyebrowPt, r.eyebrowEn),
              eyebrowColor: eyebrowColors[r.tile],
              title: context.tr(r.titlePt, r.titleEn),
              subtitle: context.tr(r.subPt, r.subEn),
              titleSize: 12,
              subtitleSize: 10,
              chevron: Ic.right13,
              chevronSize: 13,
              onTap: () => onResource(r),
            ),
        ]),
        InfoCard(
          eyebrow: boxTitle,
          mint: true,
          gap: 4,
          children: [Text(boxText, style: ts(11, 15, md, p.text))],
        ),
      ],
    );
  }
}

void _notReady(BuildContext context) => portalNote(
    context,
    'Este material ainda não está no app. O resumo em texto está abaixo.',
    'This material is not in the app yet. The text summary is below.');

class DiscountLesson extends StatelessWidget {
  const DiscountLesson({super.key});

  @override
  Widget build(BuildContext context) {
    void practice() => pushPortal(
        context,
        PracticeQuestionScreen(
          questions: discountSet(5),
          titlePt: 'Descontos e preços',
          titleEn: 'Discounts and prices',
          subtitlePt: 'Aula 2 de 4 · prática',
          subtitleEn: 'Lesson 2 of 4 · practice',
        ));
    return _Lesson(
      eyebrow: context.tr('MATEMÁTICA · 7º ANO · AULA 2 DE 4', 'MATH · 7TH GRADE · LESSON 2 OF 4'),
      title: context.tr('Descontos e preços', 'Discounts and prices'),
      subtitle: context.tr('Descubra quanto você economiza e quanto vai pagar.',
          'Find how much you save and how much you pay.'),
      time: '15 min',
      goal: context.tr('Calcule 10% e 5% de um preço e use os dois para encontrar 15%.',
          'Work out 10% and 5% of a price, then combine them to find 15%.'),
      resources: const [
        _Resource(Ic.bookLesson, 0, '01 · LER', '01 · READ', 'Quando 15% vira desconto',
            'What does 15% off mean?', '3 min · texto curto · opção sem vídeo',
            '3 min · short reading · no video needed', 0),
        _Resource(Ic.play, 1, '02 · ASSISTIR', '02 · WATCH', 'Compare duas etiquetas de preço',
            'Compare two price tags', '4 min · vídeo sugerido · resumo em texto',
            '4 min · suggested video · text summary', 1),
        _Resource(Ic.file, 2, '03 · EXPERIMENTAR', '03 · TRY IT', 'Etiquetas para uma lojinha',
            'Make price tags for a paper shop', '3 min · atividade em papel',
            '3 min · pen-and-paper activity', 2),
        _Resource(Ic.mathLesson, 0, '04 · PRATICAR', '04 · PRACTICE', 'Calcule descontos em 5 questões',
            'Work out discounts in five questions', '5 min · com dicas do $brandName',
            '5 min · with hints from $brandName', 3),
      ],
      boxTitle: context.tr('RESUMO EM TEXTO', 'TEXT SUMMARY'),
      boxText: context.tr(
          'Exemplo: 10% de R\$ 40 é R\$ 4; 5% é a metade disso. Some as duas partes para achar 15%.',
          'Example: 10% of R\$40 is R\$4; 5% is half of that. Add the two parts to find 15%.'),
      primary: context.tr('Praticar 5 questões', 'Practice 5 questions'),
      onPrimary: practice,
      onResource: (r) => r.kind == 3 ? practice() : _notReady(context),
    );
  }
}

class WaterLesson extends StatelessWidget {
  const WaterLesson({super.key});

  @override
  Widget build(BuildContext context) {
    void questions() => pushPortal(
        context,
        PracticeQuestionScreen(
          questions: waterQuestions,
          titlePt: 'Para onde vai a água?',
          titleEn: 'Where does the water go?',
          subtitlePt: 'Aula 2 de 3 · 3 perguntas',
          subtitleEn: 'Lesson 2 of 3 · 3 questions',
        ));
    return _Lesson(
      eyebrow: context.tr('CIÊNCIAS · 7º ANO · AULA 2 DE 3', 'SCIENCE · 7TH GRADE · LESSON 2 OF 3'),
      title: context.tr('Para onde vai a água?', 'Where does the water go?'),
      subtitle: context.tr('Investigue como a água líquida se transforma em vapor.',
          'Explore how liquid water changes into water vapor.'),
      time: context.tr('15 min ativos', '15 min active'),
      goal: context.tr('Explique a evaporação usando um exemplo observado em casa.',
          'Explain evaporation using something you observed at home.'),
      resources: const [
        _Resource(Ic.bookLesson, 0, '01 · LER', '01 · READ', 'O que é evaporação?',
            'What is evaporation?', '3 min · texto curto · opção sem vídeo',
            '3 min · short reading · no video needed', 0),
        _Resource(Ic.play, 1, '02 · ASSISTIR', '02 · WATCH', 'O que acontece com uma poça?',
            'What happens to a puddle?', '3 min · vídeo sugerido · resumo em texto',
            '3 min · suggested video · text summary', 1),
        _Resource(Ic.file, 2, '03 · EXPERIMENTAR', '03 · TRY IT', 'Observe duas gotas de água',
            'Watch two drops of water', '5 min ativos · revisão mais tarde',
            '5 min active · check back later', 2),
        _Resource(Ic.scienceLesson, 0, '04 · PRATICAR', '04 · PRACTICE', 'Compare duas observações',
            'Compare two observations', '4 min · 3 perguntas', '4 min · 3 questions', 3),
      ],
      boxTitle: context.tr('ATIVIDADE EM CASA', 'AT-HOME ACTIVITY'),
      boxText: context.tr(
          'Coloque uma gota em dois pratos, um ao sol e outro à sombra. Mais tarde, compare os dois e anote o que mudou.',
          'Put one drop on each of two plates: one in sunlight and one in shade. Check both later and write down what changed.'),
      primary: context.tr('Responder 3 perguntas', 'Answer 3 questions'),
      onPrimary: questions,
      onResource: (r) => r.kind == 3 ? questions() : _notReady(context),
    );
  }
}

/// Three questions for the water lesson.
const waterQuestions = [
  McQuestion(
    eyebrowPt: 'CIÊNCIAS · 7º ANO',
    eyebrowEn: 'SCIENCE · 7TH GRADE',
    leadPt: 'Duas gotas de água.',
    leadEn: 'Two drops of water.',
    askPt: 'Uma gota ficou ao sol e outra à sombra. Qual deve sumir primeiro?',
    askEn: 'One drop sat in the sun and one in the shade. Which should disappear first?',
    options: ['A gota ao sol', 'A gota à sombra', 'As duas juntas'],
    optionsEn: ['The drop in the sun', 'The drop in the shade', 'Both at the same time'],
    answer: 0,
    hintPt: 'Dica do Augustos: o calor ajuda a água a virar vapor.',
    hintEn: "Augustos' hint: heat helps water turn into vapor.",
    whyPt: 'Com mais calor, a água evapora mais rápido.',
    whyEn: 'With more heat, water evaporates faster.',
  ),
  McQuestion(
    eyebrowPt: 'CIÊNCIAS · 7º ANO',
    eyebrowEn: 'SCIENCE · 7TH GRADE',
    leadPt: 'A poça sumiu.',
    leadEn: 'The puddle is gone.',
    askPt: 'Depois de um dia de sol, a poça da rua sumiu. Para onde foi a água?',
    askEn: 'After a sunny day, the puddle on the street is gone. Where did the water go?',
    options: ['Virou vapor e foi para o ar', 'Desapareceu para sempre', 'Virou gelo'],
    optionsEn: ['It turned into vapor in the air', 'It vanished forever', 'It turned into ice'],
    answer: 0,
    hintPt: 'Dica do Augustos: a água não some, ela muda de estado.',
    hintEn: "Augustos' hint: water does not vanish, it changes state.",
    whyPt: 'A água evaporou: passou de líquido para vapor.',
    whyEn: 'The water evaporated: it went from liquid to vapor.',
  ),
  McQuestion(
    eyebrowPt: 'CIÊNCIAS · 7º ANO',
    eyebrowEn: 'SCIENCE · 7TH GRADE',
    leadPt: 'Roupa no varal.',
    leadEn: 'Clothes on the line.',
    askPt: 'Em qual dia a roupa no varal seca mais rápido?',
    askEn: 'On which day do clothes on the line dry fastest?',
    options: ['Dia frio e úmido', 'Dia quente e com vento', 'Dia de chuva'],
    optionsEn: ['A cold, damp day', 'A warm, windy day', 'A rainy day'],
    answer: 1,
    hintPt: 'Dica do Augustos: pense no que ajuda a água a evaporar.',
    hintEn: "Augustos' hint: think about what helps water evaporate.",
    whyPt: 'Calor e vento fazem a água evaporar mais rápido.',
    whyEn: 'Heat and wind make water evaporate faster.',
  ),
];
