import 'safety_data.dart';

/// Rule-based, fully offline assistant. Every number comes from [SafetyData];
/// nothing is generated or guessed. It never gives personal safety advice
/// and always points to real services (190, 192, 188).
class SafetyAssistant {
  SafetyAssistant(this.data);

  final SafetyData data;

  static const emergencyLine =
      'Emergência: 190 (Polícia) · 192 (SAMU) · 188 (CVV, apoio emocional)';

  static const _limits =
      'Esses números são registros oficiais de boletins de ocorrência. '
      'Eles não dizem se uma rua ou um horário específico é seguro. '
      'Casos podem deixar de ser registrados, então os números podem ser '
      'menores que a realidade. Poucos casos por mês mudam muito de um ano '
      'para outro.';

  static String normalize(String s) {
    const from = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const to = 'aaaaaeeeeiiiiooooouuuuc';
    var out = s.toLowerCase();
    for (var i = 0; i < from.length; i++) {
      out = out.replaceAll(from[i], to[i]);
    }
    return out;
  }

  /// True if any phrase starts at a word boundary (so "matar" does not
  /// match inside another word). [text] must already be normalized.
  static bool _has(String text, List<String> words) =>
      words.any((w) => RegExp('(^|[^a-z])${RegExp.escape(w)}').hasMatch(text));

  String reply(String question) {
    final q = normalize(question);

    if (_has(q, ['suicid', 'me matar', 'quero morrer', 'nao aguento', 'depress'])) {
      return 'Sinto muito que você esteja passando por isso. Você não está '
          'sozinho(a). Ligue agora para o 188 (CVV), é gratuito e funciona '
          'a qualquer hora. Se houver risco imediato, ligue 192 (SAMU) ou 190.\n\n'
          'Eu sou um assistente de informação e não substituo uma pessoa.';
    }
    if (_has(q, ['emergencia', 'socorro', 'urgente', 'ferido', 'assalto agora',
        'estou em perigo', 'pedir ajuda', 'chamar a policia'])) {
      return 'Se há perigo agora, ligue:\n'
          '• 190 – Polícia\n• 192 – SAMU (ambulância)\n• 188 – CVV (apoio emocional)\n\n'
          'As ligações são gratuitas. Eu não substituo a polícia, o SAMU nem '
          'um médico.';
    }
    if (_has(q, ['estupro', 'abuso', 'violencia sexual'])) {
      final head = _compare(
          'violência sexual (estupros, incluindo de vulneráveis)',
          SafetyData.sexualViolence);
      return '$head\n\nSe você ou alguém que você conhece sofreu violência: '
          '190 (Polícia), 180 (Central da Mulher) e 100 (Direitos Humanos, '
          'crianças e adolescentes). Em caso de menor de idade, procure um '
          'adulto de confiança.';
    }
    if (_has(q, ['homicidio', 'assassinato', 'morte', 'mortes'])) {
      return _compare('vítimas de homicídio doloso', SafetyData.homicideVictims);
    }
    if (_has(q, ['tentativa'])) {
      return _compare('tentativas de homicídio', SafetyData.attemptedHomicide);
    }
    if (_has(q, ['roubo', 'assalto', 'assaltaram', 'roubaram'])) {
      final rest = _compare('roubos em geral (exceto veículos e carga)',
          SafetyData.robbery,
          withFooter: false);
      final cars = _compare('roubos de veículo', SafetyData.vehicleRobbery,
          withFooter: false);
      return '$rest\n$cars\n\n$_limits\n$_footer';
    }
    if (_has(q, ['furto'])) {
      return _compare('furtos em geral (exceto veículos)', SafetyData.theft);
    }
    if (_has(q, ['violencia', 'agressao', 'briga', 'lesao', 'bater', 'bateram'])) {
      return _compare('lesões corporais dolosas (agressões)', SafetyData.assault);
    }
    if (_has(q, ['seguro', 'segura', 'seguranca', 'perigo', 'panorama', 'resumo'])) {
      return _overview();
    }
    return 'Eu respondo sobre dados oficiais de segurança de Perus (SSP-SP). '
        'Tente perguntar:\n'
        '• "Quantos roubos teve este ano?"\n'
        '• "Como está a segurança em Perus?"\n'
        '• "O que eu faço em uma emergência?"\n\n$emergencyLine';
  }

  String get _period {
    final y = data.latestYear;
    final m = data.latestMonth;
    return 'janeiro a ${SafetyData.monthNames[m - 1]} de $y';
  }

  String get _footer =>
      'Fonte: SSP-SP, Dados Mensais, ${data.district}. Dados publicados até '
      '${SafetyData.monthNames[data.latestMonth - 1]} de ${data.latestYear}. '
      'Arquivo atualizado em ${data.fetchedAt.substring(0, 10)}.';

  String _compare(String label, String crime, {bool withFooter = true}) {
    final y = data.latestYear;
    final m = data.latestMonth;
    final now = data.sum(y, crime, m);
    if (now == null) {
      return 'Dado não disponível para $label neste arquivo.';
    }
    final prev = data.hasYear(data.previousYear)
        ? data.sum(data.previousYear, crime, m)
        : null;
    final buf = StringBuffer(
        'De $_period, a ${data.district} registrou $now $label');
    if (prev == null) {
      buf.write('.');
    } else {
      buf.write(' (no mesmo período de ${data.previousYear}: $prev).');
    }
    if (withFooter) buf.write('\n\n$_limits\n$_footer');
    return buf.toString();
  }

  String _overview() {
    final parts = [
      _compare('roubos em geral (exceto veículos e carga)', SafetyData.robbery,
          withFooter: false),
      _compare('furtos em geral', SafetyData.theft, withFooter: false),
      _compare('lesões corporais dolosas', SafetyData.assault,
          withFooter: false),
      _compare('vítimas de homicídio doloso', SafetyData.homicideVictims,
          withFooter: false),
    ];
    return '${parts.join('\n')}\n\n$_limits\n'
        'Para decisões do dia a dia (caminho da escola, horários), converse '
        'com a escola e a família. Em emergência: 190 · 192 · 188.\n$_footer';
  }
}
