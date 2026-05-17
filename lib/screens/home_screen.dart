import 'package:flutter/material.dart';
import '../models/match.dart';
import '../services/database_service.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<BasketballMatch> _pastMatches = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMatches();
  }

  Future<void> _loadMatches() async {
    try {
      final matches = await DatabaseService().getAllMatches();
      if (mounted) {
        setState(() {
          _pastMatches = matches;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.sizeOf(context).width / 400;
    final iconSize = (100 * scale).clamp(60, 100).toDouble();
    final titleSize = (32 * scale).clamp(22, 36).toDouble();

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.orange))
            : _pastMatches.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.sports_basketball,
                            size: iconSize, color: Colors.orange),
                        const SizedBox(height: 8),
                        Text("HOOPS SYNC",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: titleSize,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 3)),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 28, vertical: 14),
                          ),
                          onPressed: () async {
                            await Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (c) => const SettingsScreen()));
                            _loadMatches();
                          },
                          icon: const Icon(Icons.add,
                              color: Colors.black, size: 20),
                          label: const Text("START NEW MATCH",
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      const SizedBox(height: 24),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          children: [
                            Icon(Icons.sports_basketball,
                                size: iconSize.clamp(40, 60),
                                color: Colors.orange),
                            const SizedBox(height: 4),
                            Text("HOOPS SYNC",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: titleSize.clamp(18, 28),
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 3)),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 28, vertical: 14),
                              ),
                              onPressed: () async {
                                await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (c) =>
                                            const SettingsScreen()));
                                _loadMatches();
                              },
                              icon: const Icon(Icons.add,
                                  color: Colors.black, size: 20),
                              label: const Text("START NEW MATCH",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(child: _buildHistorySection()),
                    ],
                  ),
      ),
    );
  }

  Widget _buildHistorySection() {
    return Column(
      children: [
        const Row(
          children: [
            SizedBox(width: 16),
            Icon(Icons.history, color: Colors.orange, size: 18),
            SizedBox(width: 6),
            Text("MATCH HISTORY",
                style: TextStyle(
                    color: Colors.orange,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1)),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _pastMatches.length,
            itemBuilder: (context, index) => _MatchHistoryCard(
              match: _pastMatches[index],
              onDeleted: _loadMatches,
            ),
          ),
        ),
      ],
    );
  }
}

class _MatchHistoryCard extends StatefulWidget {
  final BasketballMatch match;
  final VoidCallback onDeleted;
  const _MatchHistoryCard({required this.match, required this.onDeleted});

  @override
  State<_MatchHistoryCard> createState() => _MatchHistoryCardState();
}

class _MatchHistoryCardState extends State<_MatchHistoryCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final match = widget.match;
    final winner = match.homeTeam.score > match.awayTeam.score
        ? match.homeTeam.name
        : match.homeTeam.score == match.awayTeam.score
            ? 'TIE'
            : match.awayTeam.name;

    final dateStr =
        '${match.createdAt.month}/${match.createdAt.day}/${match.createdAt.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white12),
        borderRadius: BorderRadius.circular(10),
        color: Colors.white.withAlpha(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                match.homeTeam.name,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${match.homeTeam.score}',
                              style: TextStyle(
                                color: winner == match.homeTeam.name
                                    ? Colors.greenAccent
                                    : Colors.white,
                                fontSize: 18,
                                fontFamily: 'Courier',
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                match.awayTeam.name,
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 14),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${match.awayTeam.score}',
                              style: TextStyle(
                                color: winner == match.awayTeam.name
                                    ? Colors.greenAccent
                                    : Colors.white70,
                                fontSize: 18,
                                fontFamily: 'Courier',
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(dateStr,
                          style: const TextStyle(
                              color: Colors.white38, fontSize: 10)),
                      const SizedBox(height: 4),
                      Text(
                        winner == 'TIE' ? 'TIE' : '$winner WINS',
                        style: TextStyle(
                          color: winner == 'TIE'
                              ? Colors.amber
                              : Colors.greenAccent,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon:
                        Icon(Icons.delete_outline, color: Colors.red, size: 18),
                    onPressed: () => _confirmDelete(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    splashRadius: 16,
                  ),
                  const SizedBox(width: 4),
                  Icon(_expanded ? Icons.expand_less : Icons.expand_more,
                      color: Colors.white38, size: 20),
                ],
              ),
            ),
          ),
          // Expanded quarter breakdown
          if (_expanded) _buildQuarterBreakdown(match),
        ],
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 22),
            SizedBox(width: 8),
            Text('Delete Match',
                style: TextStyle(color: Colors.white, fontSize: 18)),
          ],
        ),
        content: Text(
          'Are you sure you want to delete the match between ${widget.match.homeTeam.name} and ${widget.match.awayTeam.name}?',
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCEL',
                style: TextStyle(
                    color: Colors.white54, fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('DELETE',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await DatabaseService().deleteMatch(widget.match.id!);
      widget.onDeleted();
    }
  }

  Widget _buildQuarterBreakdown(BasketballMatch match) {
    final qData = match.quarterHistory;
    if (qData.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.orange.withAlpha(30)),
        borderRadius: BorderRadius.circular(8),
        color: Colors.black26,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            children: [
              const SizedBox(width: 24),
              const Expanded(
                  child: Text('SCORE',
                      style: TextStyle(
                          color: Colors.orange,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center)),
              const Expanded(
                  child: Text('FOULS',
                      style: TextStyle(
                          color: Colors.orange,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center)),
            ],
          ),
          const SizedBox(height: 4),
          // Quarter rows
          ...qData.map((q) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    SizedBox(
                      width: 24,
                      child: Text(q.label,
                          style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                              fontWeight: FontWeight.bold)),
                    ),
                    Expanded(
                      child: Text(
                        '${q.homeScore}-${q.awayScore}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontFamily: 'Courier',
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${q.homeFouls}-${q.awayFouls}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.redAccent,
                            fontSize: 12,
                            fontFamily: 'Courier'),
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
