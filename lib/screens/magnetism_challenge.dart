import 'package:flutter/material.dart';
import '../services/game_state.dart';

class MagnetismChallenge extends StatefulWidget {
  @override
  _MagnetismChallengeState createState() => _MagnetismChallengeState();
}

class _MagnetismChallengeState extends State<MagnetismChallenge> {
  final cadetQuestions = [
    {
      'q': 'Which poles attract?',
      'options': ['North+North', 'North+South', 'South+South'],
      'a': 'North+South'
    },
    {
      'q': 'Like poles?',
      'options': ['Attract', 'Repel'],
      'a': 'Repel'
    },
  ];

  final engineerQuestions = [
    {
      'q': 'What creates a magnetic field?',
      'options': ['Charge motion', 'Static mass', 'Temperature'],
      'a': 'Charge motion'
    },
    {
      'q': 'An electromagnet needs',
      'options': ['Current', 'Voltage only', 'No electricity'],
      'a': 'Current'
    },
    {
      'q': 'Magnetic force relates to',
      'options': ['Mass', 'Charge and velocity', 'Color'],
      'a': 'Charge and velocity'
    },
    {
      'q': 'Poles of a magnet are called',
      'options': ['A/B', 'North/South', 'Red/Blue'],
      'a': 'North/South'
    },
    {
      'q': 'Electromagnets are used in',
      'options': ['Motors', 'Photos', 'Paper'],
      'a': 'Motors'
    },
  ];

  int index = 0;
  int correct = 0;
  List<Map> qs = [];

  @override
  void initState() {
    super.initState();
    qs = GameState.instance.player?.levelKey == 'engineer' ? engineerQuestions : cadetQuestions;
  }

  void _answer(String a) {
    if (a == qs[index]['a']) correct++;
    if (index + 1 < qs.length) {
      setState(() => index++);
    } else {
      final gs = GameState.instance;
      gs.scores.magnetism = ((correct / qs.length) * 100).round();
      Navigator.pushNamed(context, '/result');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cur = qs[index];
    return Scaffold(
      appBar: AppBar(title: Text('Magnetic Rescue')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(cur['q'], style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            ...((cur['options'] as List).map((o) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: ElevatedButton(onPressed: () => _answer(o), child: Text(o)),
                ))),
            Spacer(),
            LinearProgressIndicator(value: (index + 1) / qs.length)
          ],
        ),
      ),
    );
  }
}
