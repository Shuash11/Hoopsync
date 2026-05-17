import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/match.dart';
import '../models/team.dart';
import '../widgets/team_card.dart';
import '../widgets/clock_widgets.dart';
import 'post_game_screen.dart';

class ScoreboardScreen extends StatefulWidget {
  final BasketballMatch match;
  const ScoreboardScreen({super.key, required this.match});

  @override
  State<ScoreboardScreen> createState() => _ScoreboardScreenState();
}

class _ScoreboardScreenState extends State<ScoreboardScreen> {
  late BasketballMatch match;
  bool _isRunning = false;
  String _pauseReason = 'manual';
  final AudioPlayer _buzzerPlayer = AudioPlayer();
  final AudioPlayer _quarterBuzzerPlayer = AudioPlayer();
  final AudioPlayer _substitutionPlayer = AudioPlayer();

  // ValueNotifiers for clock values to avoid full-screen rebuilds every tick
  late final ValueNotifier<Duration> _gameTimeNotifier;
  late final ValueNotifier<int> _shotClockNotifier;
  Timer? _timer;

  // Static text styles to avoid recreation on every build
  static const _quarterLabelStyle = TextStyle(color: Colors.amber, fontSize: 15, fontWeight: FontWeight.bold);
  static const _buttonTextStyle = TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold);
  static const _actionTextStyle = TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.w600);

  @override
  void initState() {
    super.initState();
    match = widget.match;
    _gameTimeNotifier = ValueNotifier(match.gameTime);
    _shotClockNotifier = ValueNotifier(match.shotClock);
    _buzzerPlayer.setSource(AssetSource('sounds/buzzer.mp3'));
    _buzzerPlayer.setReleaseMode(ReleaseMode.stop);
    _quarterBuzzerPlayer.setSource(AssetSource('sounds/buzzer_quarter.mp3'));
    _quarterBuzzerPlayer.setReleaseMode(ReleaseMode.stop);
    _substitutionPlayer.setSource(AssetSource('sounds/substitutioin.mp3'));
    _substitutionPlayer.setReleaseMode(ReleaseMode.stop);
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      // Decrement game time
      final currentGameTime = _gameTimeNotifier.value;
      if (currentGameTime.inSeconds > 0) {
        final newGameTime = currentGameTime - const Duration(seconds: 1);
        _gameTimeNotifier.value = newGameTime;
        match.gameTime = newGameTime;
      }

      // Check game clock expiry
      if (_gameTimeNotifier.value.inSeconds <= 0) {
        _timer?.cancel();
        if (mounted) {
          setState(() {
            _isRunning = false;
            _pauseReason = 'gameClockExpired';
          });
        }
        _quarterBuzzerPlayer.seek(Duration.zero);
        _quarterBuzzerPlayer.resume();
        return;
      }

      // Decrement shot clock
      final currentShotClock = _shotClockNotifier.value;
      if (currentShotClock > 0) {
        final newShotClock = currentShotClock - 1;
        _shotClockNotifier.value = newShotClock;
        match.shotClock = newShotClock;
      }

      // Check shot clock expiry
      if (_shotClockNotifier.value <= 0) {
        _timer?.cancel();
        if (mounted) {
          setState(() {
            _isRunning = false;
            _pauseReason = 'shotClockExpired';
          });
        }
        _buzzerPlayer.seek(Duration.zero);
        _buzzerPlayer.resume();
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _toggleTimer() {
    if (_isRunning) {
      _stopTimer();
      setState(() {
        _isRunning = false;
        _pauseReason = 'manual';
      });
    } else {
      if (_pauseReason == 'gameClockExpired') {
        final resetTime = Duration(minutes: match.quarterMinutes);
        _gameTimeNotifier.value = resetTime;
        match.gameTime = resetTime;
        _shotClockNotifier.value = 24;
        match.shotClock = 24;
      } else if (_pauseReason == 'shotClockExpired') {
        _shotClockNotifier.value = 24;
        match.shotClock = 24;
      }
      setState(() {
        _pauseReason = 'manual';
        _isRunning = true;
      });
      _startTimer();
    }
  }

  void _nextPeriod() {
    match.snapshotCurrentQuarter();
    _stopTimer();
    final resetTime = Duration(minutes: match.quarterMinutes);
    _gameTimeNotifier.value = resetTime;
    match.gameTime = resetTime;
    _shotClockNotifier.value = 24;
    match.shotClock = 24;
    setState(() {
      if (match.period < 5) {
        match.period++;
      } else {
        match.period = 1;
      }
      match.prepareNextQuarter();
      _isRunning = false;
      _pauseReason = 'manual';
    });
  }

  void _finishMatch() {
    _stopTimer();
    setState(() {
      _isRunning = false;
      _pauseReason = 'manual';
    });
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => PostGameScreen(match: match)));
  }

  void _addFoul(Team team) {
    _stopTimer();
    setState(() {
      team.fouls++;
      _isRunning = false;
      _pauseReason = 'foul';
    });
  }

  void _resetShotClock24() {
    _stopTimer();
    setState(() {
      _shotClockNotifier.value = 24;
      match.shotClock = 24;
      _isRunning = false;
      _pauseReason = 'manual';
    });
  }

  void _resetShotClock14() {
    _stopTimer();
    setState(() {
      _shotClockNotifier.value = 14;
      match.shotClock = 14;
      _isRunning = false;
      _pauseReason = 'manual';
    });
  }

  void _resetGameClock() {
    _stopTimer();
    setState(() {
      _isRunning = false;
      _pauseReason = 'manual';
      final resetTime = Duration(minutes: match.quarterMinutes);
      _gameTimeNotifier.value = resetTime;
      match.gameTime = resetTime;
      _shotClockNotifier.value = 24;
      match.shotClock = 24;
    });
  }

  void _substitution() {
    _stopTimer();
    setState(() {
      _isRunning = false;
      _pauseReason = 'manual';
    });
    _substitutionPlayer.seek(const Duration(seconds: 0));
    _substitutionPlayer.resume();
  }

  @override
  void dispose() {
    _stopTimer();
    _gameTimeNotifier.dispose();
    _shotClockNotifier.dispose();
    _buzzerPlayer.dispose();
    _quarterBuzzerPlayer.dispose();
    _substitutionPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: false,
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
                  style: _quarterLabelStyle,
                ),
              ),
            ),

            const SizedBox(height: 8),
            // Game clock - only rebuilds when time changes
            ValueListenableBuilder<Duration>(
              valueListenable: _gameTimeNotifier,
              builder: (context, gameTime, child) {
                return GameClockWidget(
                  gameTime: gameTime,
                  isExpired: _pauseReason == 'gameClockExpired',
                );
              },
            ),
            const SizedBox(height: 2),
            // Shot clock - only rebuilds when shot clock changes
            ValueListenableBuilder<int>(
              valueListenable: _shotClockNotifier,
              builder: (context, shotClock, child) {
                return ShotClockWidget(
                  shotClock: shotClock,
                  isExpired: _pauseReason == 'shotClockExpired',
                );
              },
            ),

            const SizedBox(height: 8),
            // Responsive team cards row
            Expanded(
              child: RepaintBoundary(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final cardWidth = constraints.maxWidth / 2 - 12;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: cardWidth,
                          child: TeamCard(
                            name: match.homeTeam.name,
                            score: match.homeTeam.score,
                            fouls: match.homeTeam.fouls,
                            onScoreAdd: () => setState(() => match.homeTeam.score++),
                            onScoreRemove: () => setState(() {
                              if (match.homeTeam.score > 0) match.homeTeam.score--;
                            }),
                            onFoulAdd: () => _addFoul(match.homeTeam),
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: cardWidth,
                          child: TeamCard(
                            name: match.awayTeam.name,
                            score: match.awayTeam.score,
                            fouls: match.awayTeam.fouls,
                            onScoreAdd: () => setState(() => match.awayTeam.score++),
                            onScoreRemove: () => setState(() {
                              if (match.awayTeam.score > 0) match.awayTeam.score--;
                            }),
                            onFoulAdd: () => _addFoul(match.awayTeam),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            // Bottom buttons area
            RepaintBoundary(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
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
                    const SizedBox(height: 8),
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
                    const SizedBox(height: 8),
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
                    const SizedBox(height: 8),
                    // Row 4: Substitution button
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: _substitution,
                        icon: const Icon(Icons.swap_horiz, color: Colors.white, size: 20),
                        label: const Text("SUBSTITUTION", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(ctx).padding.bottom + 12),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(height: 16),
                const Text("QUARTER HISTORY", style: TextStyle(color: Colors.orange, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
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
    child: Text(label, style: _buttonTextStyle)
  );

  Widget _actionButton(IconData icon, String label, VoidCallback onPressed) => TextButton.icon(
    onPressed: onPressed,
    icon: Icon(icon, color: Colors.white54, size: 22),
    label: Text(label, style: _actionTextStyle)
  );
}
