import 'package:flutter/material.dart';
import '../data/levels.dart';
import '../services/game_state.dart';

class ResultScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final gs = GameState.instance;
    final player = gs.player?.displayName ?? 'Explorer';
    final total = gs.totalPercent();
    final completed = gs.completedLevels();
    final gamerScore = gs.levelScores.fold<int>(0, (sum, score) => sum + score * 10);
    final totalStars =
        gs.levelScores.fold<int>(0, (sum, score) => sum + _starsForScore(score));

    return Scaffold(
      appBar: AppBar(title: Text('Level Report')),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF123B2A), Color(0xFF1D6A55), Color(0xFFE9F8D8)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.all(16),
            children: [
              _HeroReportCard(
                player: player,
                total: total,
                completed: completed,
                gamerScore: gamerScore,
                totalStars: totalStars,
                message: gs.healthMessage(),
              ),
              SizedBox(height: 14),
              Text(
                'Level Results',
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
              ),
              SizedBox(height: 10),
              for (var i = 0; i < gameLevels.length; i++) ...[
                _LevelReportCard(
                  level: gameLevels[i],
                  score: gs.levelScores[i],
                ),
                SizedBox(height: 10),
              ],
              SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: () => Navigator.pushReplacementNamed(context, '/map'),
                icon: Icon(Icons.route),
                label: Text('Back to Path'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                icon: Icon(Icons.home),
                label: Text('Home'),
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
    );
  }
}

class _HeroReportCard extends StatelessWidget {
  const _HeroReportCard({
    required this.player,
    required this.total,
    required this.completed,
    required this.gamerScore,
    required this.totalStars,
    required this.message,
  });

  final String player;
  final int total;
  final int completed;
  final int gamerScore;
  final int totalStars;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFFFFF7D7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color(0xFFE2A43D), width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.24),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 94,
            decoration: BoxDecoration(
              color: Color(0xFFEFC766),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Color(0xFFB47C22), width: 2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final level in gameLevels) ...[
                  Icon(
                    level.fragmentIcon,
                    size: 34,
                    color: GameState.instance.levelScores[level.id - 1] > 0
                        ? Color(level.cubeColor)
                        : Color(0xFF8E774E),
                  ),
                  if (level.id != gameLevels.length) SizedBox(width: 10),
                ],
              ],
            ),
          ),
          SizedBox(height: 12),
          Text(
            'MISSION REPORT',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Color(0xFF5B3514),
            ),
          ),
          SizedBox(height: 6),
          Text(
            player,
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF70512B)),
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ScorePill(label: 'Score', value: gamerScore.toString()),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _ScorePill(label: 'Health', value: '$total%'),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _ScorePill(label: 'Levels', value: '$completed/5'),
              ),
            ],
          ),
          SizedBox(height: 12),
          _StarRow(stars: totalStars, maxStars: 15, large: true),
          SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _ScorePill extends StatelessWidget {
  const _ScorePill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Color(0xFF7EC45D),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Color(0xFF3F7E34), width: 2),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.90),
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelReportCard extends StatelessWidget {
  const _LevelReportCard({
    required this.level,
    required this.score,
  });

  final GameLevel level;
  final int score;

  @override
  Widget build(BuildContext context) {
    final cleared = score > 0;
    final stars = _starsForScore(score);

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cleared ? Colors.white : Color(0xFFE7ECEB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: cleared ? Color(level.cubeColor) : Colors.grey.shade500,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.14),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: cleared ? Color(level.cubeColor) : Colors.grey,
            ),
            child: Text(
              '${level.id}',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  level.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 3),
                Text(
                  cleared ? level.theme : 'Locked or not cleared',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Color(0xFF5D6B66)),
                ),
                SizedBox(height: 6),
                _StarRow(stars: stars, maxStars: 3),
              ],
            ),
          ),
          SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                cleared ? '$score%' : '--',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              Text(
                cleared ? '${score * 10} pts' : '0 pts',
                style: TextStyle(color: Color(0xFF5D6B66), fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({
    required this.stars,
    required this.maxStars,
    this.large = false,
  });

  final int stars;
  final int maxStars;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final shownStars = maxStars == 15 ? (stars / 5).round().clamp(0, 3) : stars;
    return Row(
      mainAxisAlignment: large ? MainAxisAlignment.center : MainAxisAlignment.start,
      children: [
        for (var i = 0; i < 3; i++)
          Icon(
            i < shownStars ? Icons.star : Icons.star_border,
            color: Color(0xFFFFB928),
            size: large ? 32 : 20,
          ),
        if (large) ...[
          SizedBox(width: 8),
          Text(
            '$stars/$maxStars stars',
            style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF5B3514)),
          ),
        ],
      ],
    );
  }
}

int _starsForScore(int score) {
  if (score <= 0) return 0;
  if (score < 65) return 1;
  if (score < 90) return 2;
  return 3;
}
