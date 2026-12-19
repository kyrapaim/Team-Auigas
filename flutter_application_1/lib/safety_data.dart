import 'dart:convert';

/// Official SSP-SP monthly crime counts for one police district (046 DP – Perus).
/// Loaded from assets/ssp_perus.json, written by scripts/fetch_ssp.py.
class SafetyData {
  SafetyData(this._json);

  factory SafetyData.fromJsonString(String source) =>
      SafetyData(jsonDecode(source) as Map<String, dynamic>);

  final Map<String, dynamic> _json;

  static const homicideVictims = 'Nº DE VÍTIMAS EM HOMICÍDIO DOLOSO (3)';
  static const attemptedHomicide = 'TENTATIVA DE HOMICÍDIO';
  static const assault = 'LESÃO CORPORAL DOLOSA';
  static const sexualViolence = 'TOTAL DE ESTUPRO (4)';
  static const robbery = 'ROUBO - OUTROS';
  static const vehicleRobbery = 'ROUBO DE VEÍCULO';
  static const theft = 'FURTO - OUTROS';

  static const monthNames = [
    'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho',
    'agosto', 'setembro', 'outubro', 'novembro', 'dezembro',
  ];

  String get district => (_json['district'] as String).replaceAll(' - ', ' – ');
  String get fetchedAt => _json['fetched_at'] as String;

  Map<String, dynamic> get _years => _json['years'] as Map<String, dynamic>;

  /// Latest year in the file that has at least one published month.
  int get latestYear {
    final years = _years.keys.map(int.parse).toList()..sort();
    return years.lastWhere(
      (y) => publishedMonths(y) > 0,
      orElse: () => years.last,
    );
  }

  int get previousYear => latestYear - 1;

  bool hasYear(int year) => _years.containsKey('$year');

  int publishedMonths(int year) =>
      ((_years['$year'] as Map<String, dynamic>)['published_months'] as int);

  /// Sum of a crime over months 1..[throughMonth]; null if crime/year missing.
  int? sum(int year, String crime, int throughMonth) {
    final y = _years['$year'] as Map<String, dynamic>?;
    final list = (y?['crimes'] as Map<String, dynamic>?)?[crime] as List?;
    if (list == null) return null;
    var total = 0;
    for (var i = 0; i < throughMonth && i < list.length; i++) {
      total += (list[i] as num?)?.toInt() ?? 0;
    }
    return total;
  }

  /// Latest published month, 1-based.
  int get latestMonth => publishedMonths(latestYear);
}
