class QuarterData {
  int quarter;
  int homeScore;
  int awayScore;
  int homeFouls;
  int awayFouls;

  QuarterData({
    required this.quarter,
    this.homeScore = 0,
    this.awayScore = 0,
    this.homeFouls = 0,
    this.awayFouls = 0,
  });

  String get label => quarter == 5 ? 'OT' : 'Q$quarter';

  Map<String, dynamic> toMap() => {
    'quarter': quarter,
    'homeScore': homeScore,
    'awayScore': awayScore,
    'homeFouls': homeFouls,
    'awayFouls': awayFouls,
  };

  factory QuarterData.fromMap(Map<String, dynamic> map) => QuarterData(
    quarter: map['quarter'] as int,
    homeScore: map['homeScore'] as int? ?? 0,
    awayScore: map['awayScore'] as int? ?? 0,
    homeFouls: map['homeFouls'] as int? ?? 0,
    awayFouls: map['awayFouls'] as int? ?? 0,
  );
}
