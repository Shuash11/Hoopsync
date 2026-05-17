import 'package:flutter/material.dart';
import '../utils/constants.dart';

class ScoreDisplay extends StatelessWidget {
  final int score;
  const ScoreDisplay({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    return Text(
      score.toString().padLeft(2, '0'),
      style: const TextStyle(
        fontSize: 100,
        fontFamily: 'Courier', // Monospaced for digital look
        color: AppColors.digitalRed,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}