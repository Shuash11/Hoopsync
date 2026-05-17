import 'package:flutter/material.dart';

class GameClockWidget extends StatelessWidget {
  final Duration gameTime;
  final bool isExpired;

  const GameClockWidget({
    super.key,
    required this.gameTime,
    required this.isExpired,
  });

  String _formatTime(Duration d) =>
      "${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:${(d.inSeconds.remainder(60)).toString().padLeft(2, '0')}";

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isExpired)
          const Text(
            "QUARTER OVER",
            style: TextStyle(
              color: Colors.redAccent,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            _formatTime(gameTime),
            style: TextStyle(
              fontSize: 65,
              fontFamily: 'Courier',
              color: isExpired ? Colors.red : const Color(0xFFFF8C00),
            ),
          ),
        ),
      ],
    );
  }
}

class ShotClockWidget extends StatelessWidget {
  final int shotClock;
  final bool isExpired;

  const ShotClockWidget({
    super.key,
    required this.shotClock,
    required this.isExpired,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = isExpired ? Colors.red : (shotClock <= 5 ? Colors.yellow : Colors.red);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isExpired)
          const Text(
            "SHOT CLOCK",
            style: TextStyle(
              color: Colors.redAccent,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            "$shotClock",
            style: TextStyle(
              fontSize: 32,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
