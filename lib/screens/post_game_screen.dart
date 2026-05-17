import 'package:flutter/material.dart';
import '../models/match.dart';
import '../services/database_service.dart';
import 'home_screen.dart';

class PostGameScreen extends StatefulWidget {
  final BasketballMatch match;
  const PostGameScreen({super.key, required this.match});

  @override
  State<PostGameScreen> createState() => _PostGameScreenState();
}

class _PostGameScreenState extends State<PostGameScreen> {
  bool _saving = true;

  @override
  void initState() {
    super.initState();
    _saveMatch();
  }

  Future<void> _saveMatch() async {
    try {
      // Snapshot the final quarter stats
      widget.match.snapshotCurrentQuarter();
      await DatabaseService().saveMatch(widget.match);
    } catch (_) {
      // Silently handle - match still shows to user
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.of(context).size.width / 400;
    final scoreFontSize = (40 * scale).clamp(20, 40).toDouble();
    final match = widget.match;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("FINAL SCORE", style: TextStyle(color: Colors.orange, fontSize: 30, fontWeight: FontWeight.bold)),
                const SizedBox(height: 30),
                // Quarter-by-quarter breakdown
                _buildQuarterTable(match),
                const SizedBox(height: 30),
                // Final scores
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    "${match.homeTeam.name}: ${match.homeTeam.score}",
                    style: TextStyle(fontSize: scoreFontSize, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
                const Text("vs", style: TextStyle(color: Colors.grey, fontSize: 18)),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    "${match.awayTeam.name}: ${match.awayTeam.score}",
                    style: TextStyle(fontSize: scoreFontSize, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 40),
                Text(
                  match.homeTeam.score > match.awayTeam.score
                    ? "${match.homeTeam.name} WINS!"
                    : match.homeTeam.score == match.awayTeam.score
                      ? "IT'S A TIE!"
                      : "${match.awayTeam.name} WINS!",
                  style: const TextStyle(fontSize: 24, color: Colors.greenAccent, fontWeight: FontWeight.bold),
                ),
                if (_saving) ...[
                  const SizedBox(height: 20),
                  const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.orange)),
                ],
                const SizedBox(height: 40),
                TextButton(
                  onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                    (route) => false,
                  ),
                  child: const Text("EXIT TO HOME", style: TextStyle(fontSize: 16, color: Colors.orange)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuarterTable(BasketballMatch match) {
    final qData = match.quarterHistory.where((q) => q.homeScore > 0 || q.awayScore > 0 || q.homeFouls > 0 || q.awayFouls > 0).toList();
    if (qData.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.orange.withAlpha(50)),
        borderRadius: BorderRadius.circular(12),
        color: Colors.white.withAlpha(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const SizedBox(width: 36),
              Expanded(child: Text(match.homeTeam.name, style: const TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
              Expanded(child: Text(match.awayTeam.name, style: const TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
            ],
          ),
          const SizedBox(height: 8),
          ...qData.map((q) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                SizedBox(
                  width: 36,
                  child: Text(q.label, style: const TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  child: Text(
                    "${q.homeScore}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontFamily: 'Courier', fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: Text(
                    "${q.awayScore}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontFamily: 'Courier', fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}