import 'dart:convert';
import 'quarter_data.dart';
import 'team.dart';

class BasketballMatch {
  final int? id;
  Team homeTeam;
  Team awayTeam;
  int period;
  Duration gameTime;
  int shotClock;
  int quarterMinutes;
  final DateTime createdAt;
  List<QuarterData> quarterHistory;

  BasketballMatch({
    this.id,
    required this.homeTeam,
    required this.awayTeam,
    this.period = 1,
    this.gameTime = const Duration(minutes: 12),
    this.shotClock = 24,
    this.quarterMinutes = 12,
    DateTime? createdAt,
    List<QuarterData>? quarterHistory,
  }) : createdAt = createdAt ?? DateTime.now(),
       quarterHistory = quarterHistory ?? [QuarterData(quarter: 1)];

  /// Snapshots the current quarter's scores/fouls into history.
  /// Call this before advancing to the next period.
  void snapshotCurrentQuarter() {
    // Update existing entry for this quarter
    final existingIdx = quarterHistory.indexWhere((q) => q.quarter == period);
    if (existingIdx >= 0) {
      quarterHistory[existingIdx].homeScore = homeTeam.score;
      quarterHistory[existingIdx].awayScore = awayTeam.score;
      quarterHistory[existingIdx].homeFouls = homeTeam.fouls;
      quarterHistory[existingIdx].awayFouls = awayTeam.fouls;
    } else {
      quarterHistory.add(QuarterData(
        quarter: period,
        homeScore: homeTeam.score,
        awayScore: awayTeam.score,
        homeFouls: homeTeam.fouls,
        awayFouls: awayTeam.fouls,
      ));
    }
  }

  /// Prepares the next quarter entry (call after snapshotCurrentQuarter).
  void prepareNextQuarter() {
    // Ensure there's an entry for the current (newly advanced) period
    if (quarterHistory.every((q) => q.quarter != period)) {
      quarterHistory.add(QuarterData(quarter: period));
    }
  }

  Map<String, dynamic> toMap() => {
    'homeTeamName': homeTeam.name,
    'awayTeamName': awayTeam.name,
    'homeTeamScore': homeTeam.score,
    'awayTeamScore': awayTeam.score,
    'homeTeamFouls': homeTeam.fouls,
    'awayTeamFouls': awayTeam.fouls,
    'period': period,
    'gameTimeSeconds': gameTime.inSeconds,
    'shotClock': shotClock,
    'quarterMinutes': quarterMinutes,
    'createdAt': createdAt.toIso8601String(),
    'quarterData': jsonEncode(quarterHistory.map((q) => q.toMap()).toList()),
  };

  factory BasketballMatch.fromMap(Map<String, dynamic> map) => BasketballMatch(
    id: map['id'] as int?,
    homeTeam: Team(
      name: map['homeTeamName'] as String,
      score: map['homeTeamScore'] as int,
      fouls: map['homeTeamFouls'] as int,
    ),
    awayTeam: Team(
      name: map['awayTeamName'] as String,
      score: map['awayTeamScore'] as int,
      fouls: map['awayTeamFouls'] as int,
    ),
    period: map['period'] as int? ?? 1,
    gameTime: Duration(seconds: map['gameTimeSeconds'] as int),
    shotClock: map['shotClock'] as int? ?? 24,
    quarterMinutes: map['quarterMinutes'] as int? ?? 12,
    createdAt: DateTime.parse(map['createdAt'] as String),
    quarterHistory: map['quarterData'] != null
      ? (jsonDecode(map['quarterData'] as String) as List)
          .map((e) => QuarterData.fromMap(e as Map<String, dynamic>))
          .toList()
      : null,
  );
}