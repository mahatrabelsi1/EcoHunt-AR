import 'package:flutter/material.dart';
import '../data/levels.dart';
import '../services/game_state.dart';

class MissionMapScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final completed = GameState.instance.completedLevels();

    return Scaffold(
      appBar: AppBar(
        title: Text('Mission Path'),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(
              context,
              '/mission-task',
              arguments: (completed + 1).clamp(1, gameLevels.length),
            ),
            icon: Icon(Icons.assignment_turned_in),
            tooltip: 'Open next mission',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE5F6EC), Color(0xFFEAF2FF)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Level $completed / ${gameLevels.length} cleared',
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF174B35),
                      ),
                ),
                SizedBox(height: 6),
                Text(
                  'Recover the hidden Eco Fragments. The final core needs all four earlier symbols.',
                  style: TextStyle(color: Color(0xFF3C5B50)),
                ),
                SizedBox(height: 14),
                _WizardHelper(),
                SizedBox(height: 14),
                _FragmentTracker(),
                SizedBox(height: 14),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomPaint(
                          painter: _MissionPathPainter(),
                          child: Container(),
                        ),
                        Positioned(
                          left: 16,
                          top: 16,
                          child: _MapBadge(
                            icon: Icons.public,
                            label: 'Eco Core',
                          ),
                        ),
                        for (final level in gameLevels)
                          _LevelNode(
                            level: level,
                            alignment: _nodeAlignment(level.id),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Alignment _nodeAlignment(int id) {
    const points = [
      Alignment(-0.66, 0.74),
      Alignment(0.46, 0.42),
      Alignment(-0.48, 0.08),
      Alignment(0.52, -0.30),
      Alignment(-0.08, -0.70),
    ];
    return points[id - 1];
  }
}

class _FragmentTracker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scores = GameState.instance.levelScores;
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color(0xFFB8D9C6)),
      ),
      child: Row(
        children: [
          Text(
            'Fragments',
            style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF174B35)),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final level in gameLevels)
                  _FragmentDot(
                    level: level,
                    collected: scores[level.id - 1] > 0,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WizardHelper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(0xFF102A23),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Color(0xFF8AF0B0),
            child: Icon(Icons.auto_awesome, color: Color(0xFF102A23)),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Complete real-world missions to unlock Eco Fragments.',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FragmentDot extends StatelessWidget {
  const _FragmentDot({required this.level, required this.collected});

  final GameLevel level;
  final bool collected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: collected ? Color(level.cubeColor) : Color(0xFFE1E8E4),
        border: Border.all(
          color: collected ? Colors.white : Color(0xFF9BADAA),
          width: 2,
        ),
      ),
      child: Icon(
        collected ? level.fragmentIcon : Icons.help_outline,
        size: 18,
        color: collected ? Colors.white : Color(0xFF71827C),
      ),
    );
  }
}

class _MapBadge extends StatelessWidget {
  const _MapBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Color(0xFF1B8F5A)),
          SizedBox(width: 6),
          Text(label, style: TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class _MissionPathPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFBFEFD6), Color(0xFFB9D9FF), Color(0xFFE8F6D1)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bg);

    final island = Paint()..color = Color(0xFF63B86E);
    final islandDark = Paint()..color = Color(0xFF3E8B4E);
    final points = [
      Offset(size.width * 0.17, size.height * 0.83),
      Offset(size.width * 0.73, size.height * 0.70),
      Offset(size.width * 0.26, size.height * 0.52),
      Offset(size.width * 0.76, size.height * 0.33),
      Offset(size.width * 0.46, size.height * 0.16),
    ];

    final pathPaint = Paint()
      ..color = Colors.white.withOpacity(0.86)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(path, pathPaint);

    for (final point in points) {
      canvas.drawOval(
        Rect.fromCenter(center: point, width: 150, height: 96),
        islandDark,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: point.translate(-4, -8),
          width: 138,
          height: 84,
        ),
        island,
      );
    }

    final dotPaint = Paint()..color = Colors.white.withOpacity(0.38);
    for (var i = 0; i < 24; i++) {
      final x = ((i * 79) % size.width.toInt()).toDouble();
      final y = ((i * 43) % size.height.toInt()).toDouble();
      canvas.drawCircle(Offset(x, y), 2.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LevelNode extends StatelessWidget {
  const _LevelNode({
    required this.level,
    required this.alignment,
  });

  final GameLevel level;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final state = GameState.instance;
    final unlocked = state.isLevelUnlocked(level.id);
    final score = state.levelScores[level.id - 1];
    final completed = score > 0;

    return Align(
      alignment: alignment,
      child: GestureDetector(
        onTap: unlocked
            ? () => Navigator.pushNamed(
                  context,
                  '/mission-task',
                  arguments: level.id,
                )
            : null,
        child: AnimatedContainer(
          duration: Duration(milliseconds: 180),
          width: 132,
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: unlocked ? Colors.white : Color(0xFFE0E3E5),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: completed ? Color(0xFF1B8F5A) : Color(0xFFFFFFFF),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.14),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: unlocked ? Color(level.cubeColor) : Colors.grey,
                ),
                child: Icon(
                  completed
                      ? Icons.check
                      : unlocked
                          ? Icons.play_arrow
                          : Icons.lock,
                  size: 20,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'LVL ${level.id}',
                      style:
                          TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      level.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      completed ? '$score%' : unlocked ? level.theme : 'Locked',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10, color: Color(0xFF5D6B66)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
