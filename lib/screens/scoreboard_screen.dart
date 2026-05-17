import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/match.dart';
import '../models/team.dart';
import '../widgets/team_card.dart';
import 'post_game_screen.dart';

String _formatTime(Duration d) =>
    "${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:${(d.inSeconds.remainder(60)).toString().padLeft(2, '0')}";

class ScoreboardScreen extends StatefulWidget {
  final BasketballMatch match;
  const ScoreboardScreen({super.key, required this.match});

  @override
  State<ScoreboardScreen> createState() => _ScoreboardScreenState();
}

class _ScoreboardScreenState extends State<ScoreboardScreen> {
  late BasketballMatch match;
  Timer? _timer;
  bool _isRunning = false;
  String _pauseReason = 'manual';
  final AudioPlayer _buzzerPlayer = AudioPlayer();
  final AudioPlayer _quarterBuzzerPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    match = widget.match;
    _buzzerPlayer.setSource(AssetSource('sounds/buzzer.mp3'));
    _buzzerPlayer.setReleaseMode(ReleaseMode.stop);
    _quarterBuzzerPlayer.setSource(AssetSource('sounds/buzzer_quarter.mp3'));
    _quarterBuzzerPlayer.setReleaseMode(ReleaseMode.stop);
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() {
        _isRunning = false;
        _pauseReason = 'manual';
      });
    } else {
      setState(() {
        // If resuming from an expired clock, reset it
        if (_pauseReason == 'gameClockExpired') {
          match.gameTime = Duration(minutes: match.quarterMinutes);
          match.shotClock = 24;
        } else if (_pauseReason == 'shotClockExpired') {
          match.shotClock = 24;
        }
        _pauseReason = 'manual';
        _isRunning = true;
      });

      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        bool shotClockExpired = false;
        bool gameClockExpired = false;

        setState(() {
          // Decrement game clock
          if (match.gameTime.inSeconds > 0) {
            match.gameTime -= const Duration(seconds: 1);
          } else {
            _timer?.cancel();
            _isRunning = false;
            _pauseReason = 'gameClockExpired';
            gameClockExpired = true;
          }

          // Only process shot clock if game clock is still ticking
          if (!gameClockExpired) {
            // Decrement shot clock
            if (match.shotClock > 0) {
              match.shotClock--;
            }

            // Check if shot clock expired
            if (match.shotClock == 0) {
              _timer?.cancel();
              _isRunning = false;
              _pauseReason = 'shotClockExpired';
              shotClockExpired = true;
            }
          }
        });

        // Play quarter buzzer at the exact moment game clock hits 0
        if (gameClockExpired) {
          _quarterBuzzerPlayer.seek(Duration.zero);
          _quarterBuzzerPlayer.resume();
        }
        // Play shot clock buzzer at the exact moment shot clock hits 0
        if (shotClockExpired) {
          _buzzerPlayer.seek(Duration.zero);
          _buzzerPlayer.resume();
        }
      });
    }
  }

  void _nextPeriod() {
    // Snapshot current quarter stats before advancing
    match.snapshotCurrentQuarter();
    setState(() {
      if (match.period < 5) {
        match.period++;
      } else {
        match.period = 1;
      }
      match.prepareNextQuarter();
      _resetGameClock();
    });
  }

  void _finishMatch() {
    _timer?.cancel();
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => PostGameScreen(match: match)));
  }

  void _addFoul(Team team) {
    setState(() {
      team.fouls++;
      // Auto-pause the clocks on a foul
      _timer?.cancel();
      _isRunning = false;
      _pauseReason = 'foul';
    });
  }

  void _resetShotClock24() => setState(() => match.shotClock = 24);
  void _resetShotClock14() => setState(() => match.shotClock = 14);
  
  void _resetGameClock() {
    setState(() {
      _timer?.cancel();
      _isRunning = false;
      _pauseReason = 'manual';
      match.gameTime = Duration(minutes: match.quarterMinutes); 
      match.shotClock = 24;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _buzzerPlayer.dispose();
    _quarterBuzzerPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            // Tappable Header to change quarters
            GestureDetector(
              onTap: _nextPeriod,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.orange.withAlpha(25)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  match.period == 5 ? "OVERTIME" : "QUARTER ${match.period}",
                  style: const TextStyle(color: Colors.amber, fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            
            const SizedBox(height: 8),
            // Responsive game clock
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_pauseReason == 'gameClockExpired')
                  const Text("QUARTER OVER", style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _formatTime(match.gameTime),
                    style: TextStyle(
                      fontSize: 65,
                      fontFamily: 'Courier',
                      color: _pauseReason == 'gameClockExpired' ? Colors.red : const Color(0xFFFF8C00),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_pauseReason == 'foul')
                  const Text("FOUL", style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 3)),
                if (_pauseReason == 'shotClockExpired')
                  const Text("SHOT CLOCK", style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    "${match.shotClock}",
                    style: TextStyle(
                      fontSize: 32,
                      color: _pauseReason == 'shotClockExpired' ? Colors.red : (match.shotClock <= 5 ? Colors.yellow : Colors.red),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            // Responsive team cards row
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final cardWidth = constraints.maxWidth / 2 - 12;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(width: cardWidth, child: TeamCard(
                        name: match.homeTeam.name, score: match.homeTeam.score, fouls: match.homeTeam.fouls,
                        onScoreAdd: () => setState(() => match.homeTeam.score++),
                        onScoreRemove: () => setState(() { if (match.homeTeam.score > 0) match.homeTeam.score--; }),
                        onFoulAdd: () => _addFoul(match.homeTeam),
                      )),
                      const SizedBox(width: 12),
                      SizedBox(width: cardWidth, child: TeamCard(
                        name: match.awayTeam.name, score: match.awayTeam.score, fouls: match.awayTeam.fouls,
                        onScoreAdd: () => setState(() => match.awayTeam.score++),
                        onScoreRemove: () => setState(() { if (match.awayTeam.score > 0) match.awayTeam.score--; }),
                        onFoulAdd: () => _addFoul(match.awayTeam),
                      )),
                    ],
                  );
                },
              ),
            ),
            
            // Bottom buttons area
            Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, MediaQuery.of(context).padding.bottom + 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Row 1: Play/Pause + Shot Clock buttons
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FloatingActionButton(
                          onPressed: _toggleTimer,
                          backgroundColor: _isRunning ? Colors.red : Colors.green,
                          child: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                        ),
                        const SizedBox(width: 24),
                        _shotClockButton("24s", _resetShotClock24),
                        const SizedBox(width: 16),
                        _shotClockButton("14s", _resetShotClock14),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Row 2: Action buttons
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _actionButton(Icons.skip_next, "NEXT QTR", _nextPeriod),
                        const SizedBox(width: 20),
                        _actionButton(Icons.timer, "RESET CLK", _resetGameClock),
                        const SizedBox(width: 20),
                        _actionButton(Icons.stop_circle, "END MATCH", _finishMatch),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Row 3: History button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton.icon(
                        onPressed: _showHistorySheet,
                        icon: const Icon(Icons.show_chart, color: Colors.orange, size: 20),
                        label: const Text("QUARTER HISTORY", style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  void _showHistorySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(ctx).padding.bottom + 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 16),
              Text("QUARTER HISTORY", style: const TextStyle(color: Colors.orange, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
              const SizedBox(height: 16),
              // Table
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.orange.withAlpha(40)),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header row
                    Row(
                      children: [
                        const SizedBox(width: 36),
                        Expanded(child: Text(match.homeTeam.name, style: const TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                        const SizedBox(width: 8),
                        Expanded(child: Text(match.awayTeam.name, style: const TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                      ],
                    ),
                    const Divider(color: Colors.white12, height: 16),
                    // Quarter rows
                    ...match.quarterHistory.map((q) {
                      final isCurrentQ = q.quarter == match.period;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 4),
                        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                        decoration: BoxDecoration(
                          border: isCurrentQ ? Border.all(color: Colors.orange.withAlpha(80)) : null,
                          borderRadius: BorderRadius.circular(8),
                          color: isCurrentQ ? Colors.orange.withAlpha(15) : null,
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 36,
                              child: Text(
                                q.label,
                                style: TextStyle(
                                  color: isCurrentQ ? Colors.orange : Colors.white54,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${q.homeScore}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: Colors.greenAccent, fontSize: 18, fontFamily: 'Courier', fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    '(${q.homeFouls})',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: q.homeFouls >= 5 ? Colors.red : Colors.redAccent, fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${q.awayScore}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: Colors.greenAccent, fontSize: 18, fontFamily: 'Courier', fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    '(${q.awayFouls})',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: q.awayFouls >= 5 ? Colors.red : Colors.redAccent, fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("CLOSE", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _shotClockButton(String label, VoidCallback onPressed) => ElevatedButton(
    onPressed: onPressed, 
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.grey[900],
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    ), 
    child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))
  );
  Widget _actionButton(IconData icon, String label, VoidCallback onPressed) => TextButton.icon(
    onPressed: onPressed, 
    icon: Icon(icon, color: Colors.white54, size: 22), 
    label: Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.w600))
  );
}