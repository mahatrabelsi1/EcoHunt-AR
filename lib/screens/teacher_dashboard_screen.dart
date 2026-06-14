import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/levels.dart';

class TeacherDashboardScreen extends StatefulWidget {
  @override
  _TeacherDashboardScreenState createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  final List<_StudentProgress> _students = [
    _StudentProgress(
      name: 'Amina Benali',
      team: 'Green Cadet',
      scores: [96, 88, 91, 76, 0],
      validatedMissions: [true, true, true, true, false],
      lastSeen: '2 min ago',
    ),
    _StudentProgress(
      name: 'Youssef Karim',
      team: 'Eco Engineer',
      scores: [100, 93, 85, 0, 0],
      validatedMissions: [true, true, true, false, false],
      lastSeen: '8 min ago',
    ),
    _StudentProgress(
      name: 'Lina Haddad',
      team: 'Green Cadet',
      scores: [82, 74, 0, 0, 0],
      validatedMissions: [true, true, false, false, false],
      lastSeen: '12 min ago',
    ),
    _StudentProgress(
      name: 'Adam Mansouri',
      team: 'Eco Engineer',
      scores: [91, 87, 79, 83, 72],
      validatedMissions: [true, true, true, true, true],
      lastSeen: 'Now',
    ),
    _StudentProgress(
      name: 'Nour El Idrissi',
      team: 'Green Cadet',
      scores: [68, 0, 0, 0, 0],
      validatedMissions: [true, false, false, false, false],
      lastSeen: '25 min ago',
    ),
    _StudentProgress(
      name: 'Sami Rahal',
      team: 'Eco Engineer',
      scores: [98, 95, 92, 89, 0],
      validatedMissions: [true, true, true, true, false],
      lastSeen: '4 min ago',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final wide = width >= 920;
    final stats = _DashboardStats.from(_students);

    return Scaffold(
      backgroundColor: Color(0xFFF3F8F4),
      appBar: AppBar(
        title: Text('Teacher Dashboard'),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/home'),
            icon: Icon(Icons.home),
            tooltip: 'Back to game home',
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF6FFF7), Color(0xFFEAF0FF)],
            ),
          ),
          child: ListView(
            padding: EdgeInsets.all(wide ? 24 : 16),
            children: [
              _DashboardHeader(stats: stats),
              SizedBox(height: 18),
              _StatsGrid(stats: stats, wide: wide),
              SizedBox(height: 18),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        children: [
                          _ProgressPanel(students: _students),
                          SizedBox(height: 18),
                          _StudentTable(students: _students),
                        ],
                      ),
                    ),
                    SizedBox(width: 18),
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          _ValidationQueue(
                            students: _students,
                            onToggle: _toggleValidation,
                          ),
                          SizedBox(height: 18),
                          _Leaderboard(students: _students),
                        ],
                      ),
                    ),
                  ],
                )
              else ...[
                _ProgressPanel(students: _students),
                SizedBox(height: 18),
                _ValidationQueue(
                  students: _students,
                  onToggle: _toggleValidation,
                ),
                SizedBox(height: 18),
                _Leaderboard(students: _students),
                SizedBox(height: 18),
                _StudentTable(students: _students),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _toggleValidation(_StudentProgress student, int levelIndex, bool value) {
    setState(() {
      student.validatedMissions[levelIndex] = value;
    });
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.stats});

  final _DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color(0xFF102A23),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.16),
            blurRadius: 20,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Color(0xFF8AF0B0),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.school, color: Color(0xFF102A23), size: 30),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EcoHunt Class Overview',
                  style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                SizedBox(height: 4),
                Text(
                  'Monitor real-world missions, Eco Target unlocks, fragments, and planet health.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          if (MediaQuery.of(context).size.width > 760)
            _HealthBadge(health: stats.planetHealth),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats, required this.wide});

  final _DashboardStats stats;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _StatCard(
        title: 'Students',
        value: '${stats.totalStudents}',
        icon: Icons.groups,
        color: Color(0xFF1B8F5A),
      ),
      _StatCard(
        title: 'Average Score',
        value: '${stats.averageScore}%',
        icon: Icons.analytics,
        color: Color(0xFF42A5F5),
      ),
      _StatCard(
        title: 'Fragments Found',
        value: '${stats.fragmentsFound}',
        icon: Icons.auto_awesome,
        color: Color(0xFFFFB300),
      ),
      _StatCard(
        title: 'Pending Checks',
        value: '${stats.pendingValidations}',
        icon: Icons.assignment_late,
        color: Color(0xFFAB47BC),
      ),
    ];

    return GridView.count(
      crossAxisCount: wide ? 4 : 2,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: wide ? 2.45 : 1.35,
      children: cards,
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: _panelDecoration(),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withOpacity(0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF173B2F),
                  ),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Color(0xFF61756D), fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressPanel extends StatelessWidget {
  const _ProgressPanel({required this.students});

  final List<_StudentProgress> students;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'Level Progress',
      subtitle: 'Class completion by EcoHunt station',
      child: Column(
        children: [
          for (var i = 0; i < gameLevels.length; i++)
            _LevelProgressRow(
              level: gameLevels[i],
              completedCount:
                  students.where((student) => student.scores[i] > 0).length,
              total: students.length,
            ),
        ],
      ),
    );
  }
}

class _LevelProgressRow extends StatelessWidget {
  const _LevelProgressRow({
    required this.level,
    required this.completedCount,
    required this.total,
  });

  final GameLevel level;
  final int completedCount;
  final int total;

  @override
  Widget build(BuildContext context) {
    final value = total == 0 ? 0.0 : completedCount / total;
    return Padding(
      padding: EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Color(level.cubeColor).withOpacity(0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(level.primaryIcon, color: Color(level.cubeColor), size: 20),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        level.title,
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                    Text(
                      '$completedCount/$total',
                      style: TextStyle(
                        color: Color(0xFF5A6F67),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 9,
                    backgroundColor: Color(0xFFE3ECE7),
                    color: Color(level.cubeColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ValidationQueue extends StatelessWidget {
  const _ValidationQueue({
    required this.students,
    required this.onToggle,
  });

  final List<_StudentProgress> students;
  final void Function(_StudentProgress student, int levelIndex, bool value)
      onToggle;

  @override
  Widget build(BuildContext context) {
    final items = <_ValidationItem>[];
    for (final student in students) {
      for (var i = 0; i < gameLevels.length; i++) {
        if (!student.validatedMissions[i] && _previousLevelComplete(student, i)) {
          items.add(_ValidationItem(student, i));
        }
      }
    }

    return _Panel(
      title: 'Mission Validation',
      subtitle: 'Fake teacher queue for real-world checks',
      child: Column(
        children: [
          if (items.isEmpty)
            _EmptyState(
              icon: Icons.verified,
              text: 'No pending missions. The class is clear.',
            )
          else
            for (final item in items.take(6))
              _ValidationCard(
                item: item,
                onApprove: () => onToggle(item.student, item.levelIndex, true),
              ),
        ],
      ),
    );
  }

  bool _previousLevelComplete(_StudentProgress student, int levelIndex) {
    if (levelIndex == 0) return true;
    return student.scores[levelIndex - 1] > 0;
  }
}

class _ValidationCard extends StatelessWidget {
  const _ValidationCard({required this.item, required this.onApprove});

  final _ValidationItem item;
  final VoidCallback onApprove;

  @override
  Widget build(BuildContext context) {
    final level = gameLevels[item.levelIndex];
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(0xFFFFFBF0),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color(0xFFFFE0A3)),
      ),
      child: Row(
        children: [
          Icon(level.primaryIcon, color: Color(level.cubeColor)),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.student.name,
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                Text(
                  'Validate ${level.title} task',
                  style: TextStyle(color: Color(0xFF6C5B33), fontSize: 12),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: onApprove,
            icon: Icon(Icons.check_circle, size: 18),
            label: Text('Approve'),
          ),
        ],
      ),
    );
  }
}

class _Leaderboard extends StatelessWidget {
  const _Leaderboard({required this.students});

  final List<_StudentProgress> students;

  @override
  Widget build(BuildContext context) {
    final ranked = [...students]..sort((a, b) => b.totalScore.compareTo(a.totalScore));
    return _Panel(
      title: 'Leaderboard',
      subtitle: 'Top students by current score',
      child: Column(
        children: [
          for (var i = 0; i < math.min(5, ranked.length); i++)
            _LeaderboardRow(student: ranked[i], rank: i + 1),
        ],
      ),
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  const _LeaderboardRow({required this.student, required this.rank});

  final _StudentProgress student;
  final int rank;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: rank == 1 ? Color(0xFFFFB300) : Color(0xFF1B8F5A),
            child: Text(
              '$rank',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(student.name, style: TextStyle(fontWeight: FontWeight.w900)),
                Text(
                  '${student.completedLevels}/${gameLevels.length} levels',
                  style: TextStyle(color: Color(0xFF64766F), fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '${student.totalScore}',
            style: TextStyle(
              color: Color(0xFF173B2F),
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentTable extends StatelessWidget {
  const _StudentTable({required this.students});

  final List<_StudentProgress> students;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'Student Overview',
      subtitle: 'Overall progress, fragments, health, and score',
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingTextStyle: TextStyle(
            color: Color(0xFF173B2F),
            fontWeight: FontWeight.w900,
          ),
          columns: const [
            DataColumn(label: Text('Student')),
            DataColumn(label: Text('Role')),
            DataColumn(label: Text('Levels')),
            DataColumn(label: Text('Fragments')),
            DataColumn(label: Text('Health')),
            DataColumn(label: Text('Score')),
            DataColumn(label: Text('Last Seen')),
          ],
          rows: [
            for (final student in students)
              DataRow(
                cells: [
                  DataCell(Text(student.name)),
                  DataCell(Text(student.team)),
                  DataCell(Text('${student.completedLevels}/${gameLevels.length}')),
                  DataCell(_FragmentStrip(student: student)),
                  DataCell(_HealthText(health: student.planetHealth)),
                  DataCell(Text('${student.totalScore}')),
                  DataCell(Text(student.lastSeen)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _FragmentStrip extends StatelessWidget {
  const _FragmentStrip({required this.student});

  final _StudentProgress student;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < gameLevels.length; i++)
          Padding(
            padding: EdgeInsets.only(right: 4),
            child: Icon(
              student.scores[i] > 0 ? gameLevels[i].fragmentIcon : Icons.lock,
              size: 17,
              color: student.scores[i] > 0
                  ? Color(gameLevels[i].cubeColor)
                  : Color(0xFFB0BDB8),
            ),
          ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Color(0xFF173B2F),
            ),
          ),
          SizedBox(height: 3),
          Text(subtitle, style: TextStyle(color: Color(0xFF61756D))),
          SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _HealthBadge extends StatelessWidget {
  const _HealthBadge({required this.health});

  final String health;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: [
          Icon(Icons.public, color: Color(0xFF8AF0B0), size: 18),
          SizedBox(width: 6),
          Text(
            health,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _HealthText extends StatelessWidget {
  const _HealthText({required this.health});

  final String health;

  @override
  Widget build(BuildContext context) {
    final danger = health.contains('danger');
    final color = danger ? Color(0xFFD32F2F) : Color(0xFF1B8F5A);
    return Text(
      health,
      style: TextStyle(color: color, fontWeight: FontWeight.w800),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Color(0xFFE4F7EA),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: Color(0xFF1B8F5A)),
          SizedBox(width: 10),
          Expanded(
            child: Text(text, style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _StudentProgress {
  _StudentProgress({
    required this.name,
    required this.team,
    required this.scores,
    required this.validatedMissions,
    required this.lastSeen,
  });

  final String name;
  final String team;
  final List<int> scores;
  final List<bool> validatedMissions;
  final String lastSeen;

  int get completedLevels => scores.where((score) => score > 0).length;
  int get totalScore => scores.fold<int>(0, (sum, score) => sum + score * 10);
  int get fragments => completedLevels;

  int get averageScore {
    final completed = scores.where((score) => score > 0).toList();
    if (completed.isEmpty) return 0;
    return (completed.reduce((a, b) => a + b) / completed.length).round();
  }

  String get planetHealth {
    final avg = averageScore;
    if (avg == 0 || completedLevels <= 1) return 'Planet in danger';
    if (avg < 78 || completedLevels < 4) return 'Planet recovering';
    return 'Planet saved';
  }
}

class _DashboardStats {
  const _DashboardStats({
    required this.totalStudents,
    required this.averageScore,
    required this.fragmentsFound,
    required this.pendingValidations,
    required this.planetHealth,
  });

  final int totalStudents;
  final int averageScore;
  final int fragmentsFound;
  final int pendingValidations;
  final String planetHealth;

  static _DashboardStats from(List<_StudentProgress> students) {
    final averages = students.map((student) => student.averageScore).toList();
    final average = averages.isEmpty
        ? 0
        : (averages.reduce((a, b) => a + b) / averages.length).round();
    final fragments = students.fold<int>(
      0,
      (sum, student) => sum + student.fragments,
    );
    final pending = students.fold<int>(0, (sum, student) {
      var count = 0;
      for (var i = 0; i < gameLevels.length; i++) {
        final previousDone = i == 0 || student.scores[i - 1] > 0;
        if (previousDone && !student.validatedMissions[i]) count++;
      }
      return sum + count;
    });

    final health = average < 60
        ? 'Planet in danger'
        : average < 82
            ? 'Planet recovering'
            : 'Planet saved';

    return _DashboardStats(
      totalStudents: students.length,
      averageScore: average,
      fragmentsFound: fragments,
      pendingValidations: pending,
      planetHealth: health,
    );
  }
}

class _ValidationItem {
  const _ValidationItem(this.student, this.levelIndex);

  final _StudentProgress student;
  final int levelIndex;
}

BoxDecoration _panelDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(8),
    border: Border.all(color: Color(0xFFCFE8D8)),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.05),
        blurRadius: 16,
        offset: Offset(0, 8),
      ),
    ],
  );
}
