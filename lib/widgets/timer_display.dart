import 'package:flutter/material.dart';

String _twoDigits(int n) => n.toString().padLeft(2, "0");

class TimerDisplay extends StatelessWidget {
  final Duration duration;
  final int shotClock;

  const TimerDisplay({
    super.key, 
    required this.duration, 
    required this.shotClock
  });

  @override
  Widget build(BuildContext context) {
    final minutes = _twoDigits(duration.inMinutes.remainder(60));
    final seconds = _twoDigits(duration.inSeconds.remainder(60));

    return Column(
      children: [
        // Main Game Clock
        Text(
          "$minutes:$seconds",
          style: const TextStyle(
            fontSize: 60, 
            fontWeight: FontWeight.bold, 
            fontFamily: 'Courier', // Monospaced font looks like a real scoreboard
            color: Colors.redAccent
          ),
        ),
        // Shot Clock
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.orange, width: 2),
          ),
          child: Text(
            "$shotClock",
            style: const TextStyle(
              fontSize: 40, 
              color: Colors.orange, 
              fontWeight: FontWeight.bold
            ),
          ),
        ),
      ],
    );
  }
}