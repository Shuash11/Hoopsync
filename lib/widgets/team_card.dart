import 'package:flutter/material.dart';

class TeamCard extends StatelessWidget {
  final String name;
  final int score;
  final int fouls;
  final VoidCallback onScoreAdd;
  final VoidCallback onScoreRemove;
  final VoidCallback onFoulAdd;

  const TeamCard({
    super.key,
    required this.name,
    required this.score,
    required this.fouls,
    required this.onScoreAdd,
    required this.onScoreRemove,
    required this.onFoulAdd,
  });

  static const Color _foulColor5 = Colors.red;
  static const Color _foulColorDefault = Colors.amber;
  static const double _minIconSize = 16;

  @override
  Widget build(BuildContext context) {
    final foulColor = fouls >= 5 ? _foulColor5 : _foulColorDefault;

    return Column(
      mainAxisSize: MainAxisSize.max,
      children: [
        Text(
          name.toUpperCase(),
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                IconButton(
                  onPressed: onScoreAdd,
                  constraints: const BoxConstraints(minWidth: 20, maxWidth: 32, minHeight: 20, maxHeight: 32),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.keyboard_arrow_up, color: Colors.green, size: _minIconSize),
                ),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        "$score",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 120,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Courier',
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onScoreRemove,
                  constraints: const BoxConstraints(minWidth: 20, maxWidth: 32, minHeight: 20, maxHeight: 32),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.keyboard_arrow_down, color: Colors.redAccent, size: _minIconSize),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: onFoulAdd,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: foulColor.withAlpha(25),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: foulColor, width: 1.5),
            ),
            child: Text(
              "FOULS: $fouls",
              style: TextStyle(
                color: foulColor,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
          ),
        ),
      ],
    );
  }
}