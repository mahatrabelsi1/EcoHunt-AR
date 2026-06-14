import 'package:flutter/material.dart';
import '../data/levels.dart';
import '../services/game_state.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final gs = GameState.instance;
    final levelName = gs.player?.displayName ?? 'Explorer';
    final completed = gs.completedLevels();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF103D2A), Color(0xFF1C6E55), Color(0xFF8ED6A5)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'EcoHunt AR',
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                SizedBox(height: 4),
                Text(
                  '$levelName campaign',
                  style: TextStyle(color: Colors.white.withOpacity(0.82), fontSize: 16),
                ),
                SizedBox(height: 28),
                Container(
                  padding: EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.20),
                        blurRadius: 22,
                        offset: Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mission Path',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Complete real-world missions, earn Eco Targets, scan them, and restore the Eco Core.',
                        style: TextStyle(color: Color(0xFF51665E)),
                      ),
                      SizedBox(height: 18),
                      LinearProgressIndicator(
                        value: completed / gameLevels.length,
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      SizedBox(height: 8),
                      Text('$completed of ${gameLevels.length} levels cleared'),
                    ],
                  ),
                ),
                Spacer(),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/map'),
                  icon: Icon(Icons.route),
                  label: Text(completed == 0 ? 'Start Path' : 'Resume Path'),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    textStyle: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ),
                SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/result'),
                  icon: Icon(Icons.flag),
                  label: Text('Planet Status'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: Colors.white70),
                    padding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
                SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/teacher'),
                  icon: Icon(Icons.school),
                  label: Text('Teacher Mode'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: Colors.white70),
                    padding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
