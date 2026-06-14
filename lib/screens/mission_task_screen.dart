import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../data/levels.dart';
import '../services/game_state.dart';

class MissionTaskScreen extends StatefulWidget {
  @override
  _MissionTaskScreenState createState() => _MissionTaskScreenState();
}

class _MissionTaskScreenState extends State<MissionTaskScreen> {
  late final FlutterTts _tts;
  bool _loaded = false;
  int _levelId = 1;

  @override
  void initState() {
    super.initState();
    _tts = FlutterTts();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(1.30);
    _tts.setPitch(1.05);
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args is int) _levelId = args.clamp(1, gameLevels.length);
      _loaded = true;
    }

    final level = gameLevels[_levelId - 1];
    final validated = GameState.instance.isRealWorldMissionValidated(level.id);

    return Scaffold(
      appBar: AppBar(title: Text('Real World Mission')),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF3FFF6), Color(0xFFEAF0FF)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.all(18),
            children: [
              _WizardMessage(
                color: Color(level.cubeColor),
                text: level.wizardSpeech,
                onSpeak: () => _tts.speak(level.wizardSpeech),
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Color(level.cubeColor), width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Color(level.cubeColor).withOpacity(0.16),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            level.primaryIcon,
                            color: Color(level.cubeColor),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Level ${level.id}: ${level.title}',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF173B2F),
                                ),
                              ),
                              Text(
                                'Real World before Digital World',
                                style: TextStyle(color: Color(0xFF5B6E67)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 18),
                    Text(
                      level.taskDescription,
                      style: TextStyle(
                        height: 1.35,
                        color: Color(0xFF2F463D),
                        fontSize: 15,
                      ),
                    ),
                    SizedBox(height: 16),
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: validated
                            ? Color(0xFFE3F8EA)
                            : Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            validated
                                ? Icons.verified
                                : Icons.assignment_turned_in,
                            color: validated
                                ? Color(0xFF1B8F5A)
                                : Color(0xFFB47A00),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              validated
                                  ? 'Teacher validation complete. Eco Target unlocked.'
                                  : 'Ask your teacher to validate the activity. For demo mode, use I Completed The Task.',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () {
                  GameState.instance.validateRealWorldMission(level.id);
                  Navigator.pushReplacementNamed(
                    context,
                    '/qr',
                    arguments: level.id,
                  );
                },
                icon: Icon(Icons.check_circle),
                label: Text('I Completed The Task'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  textStyle: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.arrow_back),
                label: Text('Back'),
                style: OutlinedButton.styleFrom(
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

class _WizardMessage extends StatelessWidget {
  const _WizardMessage({
    required this.color,
    required this.text,
    required this.onSpeak,
  });

  final Color color;
  final String text;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Color(0xFF102A23),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.14),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
            ),
            child: Icon(Icons.auto_awesome, color: Colors.white),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Wizard Guide',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  text,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white70, height: 1.25),
                ),
                SizedBox(height: 10),
                TextButton.icon(
                  onPressed: onSpeak,
                  icon: Icon(Icons.volume_up, size: 18),
                  label: Text('Play narration'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.zero,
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
