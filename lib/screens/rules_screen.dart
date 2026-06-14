import 'package:flutter/material.dart';

class RulesScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEAF8EF), Color(0xFFEAF0FF)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.all(24),
            children: [
              SizedBox(height: 12),
              Text(
                'Rules of the Game',
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      color: Color(0xFF174B35),
                      fontWeight: FontWeight.w900,
                    ),
              ),
              SizedBox(height: 8),
              Text(
                'EcoHunt AR takes place in two worlds: the Real World and the Digital Eco World.',
                style: TextStyle(fontSize: 16, color: Color(0xFF41584F)),
              ),
              SizedBox(height: 22),
              _RuleTile(
                icon: Icons.nature_people,
                title: 'Real World Missions',
                text:
                    'Students complete environmental missions and scientific challenges before unlocking digital content.',
              ),
              _RuleTile(
                icon: Icons.view_in_ar,
                title: 'Digital Eco World',
                text:
                    'Scanning Eco Targets unlocks 3D objects, learning content, quizzes, fragments, and progression.',
              ),
              _RuleTile(
                icon: Icons.verified_user,
                title: 'Teacher Validation',
                text:
                    'Teachers validate activities, track progress, and help students earn image targets.',
              ),
              _RuleTile(
                icon: Icons.auto_awesome,
                title: 'Goal',
                text:
                    'Collect Eco Fragments, restore the Eco Core, and save the planet.',
              ),
              SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, '/wizard-intro'),
                icon: Icon(Icons.play_arrow),
                label: Text('Start the Adventure'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  textStyle: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RuleTile extends StatelessWidget {
  const _RuleTile({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color(0xFFCFE8D8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Color(0xFFE4F7EA),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Color(0xFF1B8F5A)),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF174B35),
                  ),
                ),
                SizedBox(height: 4),
                Text(text, style: TextStyle(color: Color(0xFF4E625B))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
