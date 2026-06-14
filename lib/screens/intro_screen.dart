import 'package:flutter/material.dart';
import '../widgets/level_button.dart';
import '../services/game_state.dart';

class IntroScreen extends StatefulWidget {
  @override
  _IntroScreenState createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  void _select(String key) {
    GameState.instance.setLevel(key);
    GameState.instance.resetScores();
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 24),
              Text(
                'EcoHunt AR',
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      color: Colors.green[800],
                      fontWeight: FontWeight.bold,
                    ),
              ),
              SizedBox(height: 8),
              Text(
                'Choose your role before entering the real-world and digital Eco adventure.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Spacer(),
              LevelButton(
                label: 'Green Cadet 15-18',
                onTap: () => _select('cadet'),
              ),
              SizedBox(height: 12),
              LevelButton(
                label: 'Eco Engineer 19-25',
                onTap: () => _select('engineer'),
              ),
              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
