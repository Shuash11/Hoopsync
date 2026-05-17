class Team {
  final int? id;
  String name;
  int score;
  int fouls;

  Team({this.id, required this.name, this.score = 0, this.fouls = 0});

  Map<String, dynamic> toMap() => {
    'name': name,
    'score': score,
    'fouls': fouls,
  };

  factory Team.fromMap(Map<String, dynamic> map) => Team(
    id: map['id'] as int?,
    name: map['name'] as String,
    score: map['score'] as int,
    fouls: map['fouls'] as int,
  );
}