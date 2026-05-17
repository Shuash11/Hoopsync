import 'package:flutter/material.dart';
import 'scoreboard_screen.dart';
import '../models/match.dart';
import '../models/team.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _homeController = TextEditingController(text: "HOME");
  final _awayController = TextEditingController(text: "GUEST");
  int _minutes = 12;

  @override
  void dispose() {
    _homeController.dispose();
    _awayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("Match Setup"), backgroundColor: Colors.black),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _homeController,
                  decoration:
                      const InputDecoration(labelText: "Home Team Name"),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _awayController,
                  decoration:
                      const InputDecoration(labelText: "Away Team Name"),
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 20),
                DropdownButton<int>(
                  value: _minutes,
                  dropdownColor: Colors.grey[900],
                  isExpanded: true,
                  items: [1, 5, 8, 10, 12]
                      .map((m) => DropdownMenuItem(
                          value: m, child: Text("$m Minutes Per Quarter")))
                      .toList(),
                  onChanged: (v) => setState(() => _minutes = v!),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50)),
                  onPressed: () {
                    FocusScope.of(context).unfocus();
                    final match = BasketballMatch(
                      homeTeam: Team(name: _homeController.text),
                      awayTeam: Team(name: _awayController.text),
                      gameTime: Duration(minutes: _minutes),
                      quarterMinutes: _minutes,
                    );
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (c) => ScoreboardScreen(match: match)));
                  },
                  child: const Text("CONFIRM & GO TO COURT"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
