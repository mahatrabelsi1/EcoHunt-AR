import 'package:flutter/material.dart';
import '../services/game_state.dart';

class ClimateChallenge extends StatefulWidget {
  @override
  _ClimateChallengeState createState() => _ClimateChallengeState();
}

class _ClimateChallengeState extends State<ClimateChallenge> {
  // For engineer: item -> cost, sustainability value
  final solutions = [
    {'name': 'Solar farm', 'cost': 400, 'value': 80},
    {'name': 'Wind turbines', 'cost': 300, 'value': 70},
    {'name': 'Public transport', 'cost': 250, 'value': 60},
    {'name': 'Forest protection', 'cost': 200, 'value': 75},
    {'name': 'Coal plant', 'cost': 150, 'value': -50},
  ];

  int budget = 1000;
  Map<String, bool> selected = {};
  String cadetChoice = '';

  @override
  void initState() {
    super.initState();
    selected = {for (var s in solutions) s['name'] as String: false};
  }

  void _finish() {
    final gs = GameState.instance;
    if (gs.player?.levelKey == 'cadet') {
      // simple scoring: correct choices count as 100 or 0
      gs.scores.climate = cadetChoice.isNotEmpty ? 100 : 20;
    } else {
      int valueSum = 0;
      for (var s in solutions) {
        if (selected[s['name']] == true) valueSum += s['value'] as int;
      }
      // map valueSum to 0-100 roughly
      final score = (valueSum.clamp(-100, 300) + 100) * 100 ~/ 400;
      gs.scores.climate = score;
    }
    Navigator.pushNamed(context, '/result');
  }

  @override
  Widget build(BuildContext context) {
    final isEngineer = GameState.instance.player?.levelKey == 'engineer';
    return Scaffold(
      appBar: AppBar(title: Text('Climate Emergency')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text('Choose actions to improve the environment'),
            SizedBox(height: 8),
            if (!isEngineer) ...[
              ListTile(
                title: Text('Plant trees'),
                leading: Radio<String>(value: 'plant', groupValue: cadetChoice, onChanged: (v) => setState(() => cadetChoice = v!)),
              ),
              ListTile(
                title: Text('Build parking lot'),
                leading: Radio<String>(value: 'parking', groupValue: cadetChoice, onChanged: (v) => setState(() => cadetChoice = v!)),
              ),
            ] else ...[
              Text('Budget: $budget'),
              Expanded(
                child: ListView(
                  children: solutions.map((s) {
                    final name = s['name'] as String;
                    final cost = s['cost'] as int;
                    return CheckboxListTile(
                      title: Text('$name (cost $cost)'),
                      subtitle: Text('Impact ${s['value']}'),
                      value: selected[name],
                      onChanged: (v) {
                        setState(() {
                          if (v == true && budget - cost >= 0) {
                            selected[name] = true;
                            budget -= cost;
                          } else if (v == false) {
                            selected[name] = false;
                            budget += cost;
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              )
            ],
            ElevatedButton(onPressed: _finish, child: Text('Finish'))
          ],
        ),
      ),
    );
  }
}
