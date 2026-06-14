import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../data/levels.dart';
import '../services/game_state.dart';

class LevelPlayScreen extends StatefulWidget {
  @override
  _LevelPlayScreenState createState() => _LevelPlayScreenState();
}

class _LevelPlayScreenState extends State<LevelPlayScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion;
  late final FlutterTts _tts;
  
  bool _loadedArgs = false;
  bool _scanned = false;
  bool _objectActivated = false;
  bool _rewardReady = false;
  bool _celebrating = false;
  final List<bool> _coreSlots = List.filled(4, false);
  int _wrongAttempts = 0;
  String? _selected;
  String? _wrongOption;
  String _feedback = '';

  // Mini-quiz state (for all levels)
  bool _miniIntroDone = false;
  int _miniIndex = 0;
  int _miniCorrect = 0;
  String? _miniSelected;
  bool _miniFinished = false;

  // Mini-quiz data for all levels
  late final Map<int, List<Map<String, dynamic>>> _miniQuizzes;

  @override
  void initState() {
    super.initState();

    // Initialize mini-quiz data for all levels
    _miniQuizzes = {
      1: [
        {
          'question': 'What material is this object mainly made from?',
          'options': ['Plastic', 'Glass', 'Metal'],
          'answer': 'Plastic',
          'explanation': 'Correct! A water bottle is usually made from plastic.',
          'hint': 'This plastic is recyclable. Most drink bottles are made from recyclable plastic that can be reused to make new products.',
        },
        {
          'question': 'What should we do with a clean empty plastic bottle?',
          'options': ['Recycle it', 'Throw it in nature', 'Burn it'],
          'answer': 'Recycle it',
          'explanation': 'Yes! Recycling gives the bottle a second life.',
          'hint': 'Recycling is important because it prevents plastic waste from polluting our oceans and landfills.',
        },
        {
          'question': 'Why is recycling important?',
          'options': [
            'It reduces waste',
            'It creates more pollution',
            'It wastes resources',
          ],
          'answer': 'It reduces waste',
          'explanation': 'Exactly! Recycling helps reduce pollution and saves resources.',
          'hint': 'Reducing waste through recycling saves energy and protects our environment for future generations.',
        },
      ],
      2: [
        {
          'question': 'Which trees help a forest recover best?',
          'options': ['Native trees', 'Imported trees', 'Plastic trees'],
          'answer': 'Native trees',
          'explanation': 'Correct! Native trees are adapted to the local environment.',
          'hint': 'Native trees belong naturally in a forest. They grow well and support local wildlife better than imported species.',
        },
        {
          'question': 'What do native forests need to stay healthy?',
          'options': ['Protected space', 'Constant fires', 'Pollution'],
          'answer': 'Protected space',
          'explanation': 'Yes! Protected areas allow forests to grow strong.',
          'hint': 'When forests are protected from cutting and pollution, they can regenerate and support the ecosystem.',
        },
        {
          'question': 'How does a healthy forest help our planet?',
          'options': [
            'Creates oxygen and absorbs carbon',
            'Produces pollution',
            'Destroys wildlife',
          ],
          'answer': 'Creates oxygen and absorbs carbon',
          'explanation': 'Exactly! Forests are the lungs of our planet.',
          'hint': 'Trees absorb carbon dioxide and release oxygen, making our air cleaner and fighting climate change.',
        },
      ],
      3: [
        {
          'question': 'Which energy source comes from the sun?',
          'options': ['Solar power', 'Coal', 'Diesel'],
          'answer': 'Solar power',
          'explanation': 'Correct! Solar power is captured from sunlight.',
          'hint': 'Solar panels turn sunlight directly into electricity. The sun sends this energy to us every single day.',
        },
        {
          'question': 'Why is solar power renewable?',
          'options': [
            'The sun always rises',
            'It creates pollution',
            'It runs out quickly',
          ],
          'answer': 'The sun always rises',
          'explanation': 'Yes! The sun is a constant energy source.',
          'hint': 'The sun will continue to rise for billions of years, so we will never run out of solar energy.',
        },
        {
          'question': 'What is an advantage of renewable energy?',
          'options': [
            'It does not harm the environment',
            'It pollutes the air',
            'It creates toxic waste',
          ],
          'answer': 'It does not harm the environment',
          'explanation': 'Exactly! Renewable energy is clean energy.',
          'hint': 'Unlike coal or oil, renewable energy like solar does not release harmful gases into our atmosphere.',
        },
      ],
      4: [
        {
          'question': 'Which magnetic poles attract each other?',
          'options': ['North and South', 'North and North', 'South and South'],
          'answer': 'North and South',
          'explanation': 'Correct! Opposite poles attract.',
          'hint': 'Remember: opposite poles attract, and the same poles push away. North attracts South.',
        },
        {
          'question': 'What happens when two south poles meet?',
          'options': [
            'They push away',
            'They attract strongly',
            'Nothing happens',
          ],
          'answer': 'They push away',
          'explanation': 'Yes! Like poles repel each other.',
          'hint': 'When the same poles face each other, they repel or push away from one another.',
        },
        {
          'question': 'How do magnets create a field?',
          'options': [
            'An invisible force around them',
            'They spin very fast',
            'They produce light',
          ],
          'answer': 'An invisible force around them',
          'explanation': 'Exactly! Magnets create an invisible magnetic field.',
          'hint': 'Every magnet creates an invisible field of energy around it that attracts or repels other magnets.',
        },
      ],
      5: [
        {
          'question': 'What is the best way to help the planet?',
          'options': ['Reuse and repair', 'Waste everything', 'Ignore problems'],
          'answer': 'Reuse and repair',
          'explanation': 'Correct! Reusing items reduces waste.',
          'hint': 'By reusing and repairing things instead of throwing them away, we reduce the need to make new products.',
        },
        {
          'question': 'Which habit saves the most resources?',
          'options': [
            'Using things longer',
            'Buying everything new',
            'Throwing things away',
          ],
          'answer': 'Using things longer',
          'explanation': 'Yes! Extended use saves resources.',
          'hint': 'The longer we use something, the less we need to produce new items, saving energy and materials.',
        },
        {
          'question': 'What is a sustainable habit?',
          'options': [
            'Protecting the planet for future generations',
            'Using all resources now',
            'Ignoring environmental problems',
          ],
          'answer': 'Protecting the planet for future generations',
          'explanation': 'Exactly! Sustainability means protecting Earth for the future.',
          'hint': 'Sustainable practices ensure that our planet stays healthy and has enough resources for people in the future.',
        },
      ],
    };

    _tts = FlutterTts();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(1.30);
    _tts.setPitch(1.0);
    _tts.awaitSpeakCompletion(true);

    _motion = AnimationController(
      vsync: this,
      duration: Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _tts.stop();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments;
    final levelId = _levelIdFromArgs(args);
    if (!_loadedArgs) {
      _scanned = _scannedFromArgs(args);
      _loadedArgs = true;
    }

    final level = gameLevels[levelId - 1];
    final isFinal = level.id == gameLevels.length;
    final isEngineer = GameState.instance.player?.levelKey == 'engineer';

    return Scaffold(
      appBar: AppBar(title: Text('Level ${level.id}: ${level.title}')),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF6FFF7), Color(0xFFEAF0FF)],
              ),
            ),
            child: SafeArea(
              child: ListView(
                padding: EdgeInsets.all(16),
                children: [
                  _StoryCard(
                    level: level,
                    scanned: _scanned,
                    activated: _objectActivated,
                    rewardReady: _rewardReady,
                    onScan: () => Navigator.pushNamed(
                      context,
                      '/qr',
                      arguments: level.id,
                    ),
                  ),
                  SizedBox(height: 14),
                  if (_scanned)
                    isFinal
                        ? _FinalCoreStage(
                            level: level,
                            slots: _coreSlots,
                            onTapSlot: (index) {
                              setState(() {
                                _coreSlots[index] = true;
                                final complete =
                                    _coreSlots.every((slot) => slot);
                                final miniReady =
                                    _miniFinished && _miniCorrect >= 2;
                                _objectActivated = complete && miniReady;
                                _feedback = complete && miniReady
                                    ? 'The Eco Core is open. Answer the final question.'
                                    : complete
                                        ? 'The Eco Core is restored. Complete the mini quiz to unlock the final question.'
                                    : 'Fragment ${index + 1} locked into the core.';
                                _wrongOption = null;
                              });
                            },
                          )
                        : _DiscoveryStage(
                            level: level,
                            isFinal: false,
                            activated: _objectActivated,
                            motion: _motion,
                            onActivate: () {
                              setState(() {
                                if (_miniQuizzes.containsKey(level.id)) {
                                  _feedback =
                                      'Object discovered. Start the voice guide to unlock the challenge.';
                                } else {
                                  _objectActivated = true;
                                  _feedback =
                                      'Clue unlocked. Answer the mission question.';
                                }
                                _wrongOption = null;
                              });
                            },
                          ),
                  if (_miniQuizzes.containsKey(level.id) && _scanned && !_miniIntroDone) ...[
                    SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: () => _playMiniIntro(level),
                      icon: Icon(Icons.volume_up),
                      label: Text('Start Voice Guide Challenge'),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ],
                  if (_miniQuizzes.containsKey(level.id) && _miniIntroDone && !_objectActivated) ...[
                    SizedBox(height: 14),
                    _Level1MiniQuizCard(
                      question:
                          _miniQuizzes[level.id]![_miniIndex]['question'],
                      options: List<String>.from(
                          _miniQuizzes[level.id]![_miniIndex]['options']),
                      selected: _miniSelected,
                      index: _miniIndex,
                      correctCount: _miniCorrect,
                      finished: _miniFinished,
                      onSelected: (option) {
                        setState(() {
                          _miniSelected = option;
                        });
                      },
                      onSubmit: () => _submitMiniAnswer(level),
                      onRetry: _retryMiniQuiz,
                    ),
                  ],
                  if (_objectActivated) ...[
                    SizedBox(height: 14),
                    _QuestionCard(
                      level: level,
                      prompt: isEngineer
                          ? '${level.prompt} Explain like an engineer.'
                          : level.prompt,
                      selected: _selected,
                      wrongOption: _wrongOption,
                      onSelected: (option) => setState(() {
                        _selected = option;
                        if (_wrongOption == option) _wrongOption = null;
                      }),
                      onSubmit: () => _finish(level),
                    ),
                  ],
                  if (_feedback.isNotEmpty) ...[
                    SizedBox(height: 12),
                    _FeedbackCard(
                      text: _feedback,
                      isWarning: _wrongOption != null,
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (_celebrating) _CelebrationOverlay(level: level),
        ],
      ),
    );
  }

  int _levelIdFromArgs(Object? args) {
    if (args is int) return args.clamp(1, gameLevels.length);
    if (args is Map && args['levelId'] is int) {
      return (args['levelId'] as int).clamp(1, gameLevels.length);
    }
    return 1;
  }

  bool _scannedFromArgs(Object? args) {
    return args is Map && args['scanned'] == true;
  }

  void _finish(GameLevel level) {
    if (_selected == null) {
      setState(() => _feedback = 'Choose an answer first.');
      return;
    }

    final correct = _selected == level.answer;
    if (!correct) {
      setState(() {
        _wrongAttempts += 1;
        _wrongOption = _selected;
        _feedback = '${level.aiHint}\nScore penalty: -${_wrongAttempts * 15} points so far.';
      });
      return;
    }

    setState(() {
      _wrongOption = null;
      _celebrating = true;
      _feedback = 'Correct. Get ready for the photo moment.';
    });

    Future.delayed(Duration(milliseconds: 1200), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        '/photo',
        arguments: {
          'levelId': level.id,
          'wrongAttempts': _wrongAttempts,
        },
      );
    });
  }

  Future<void> _playMiniIntro(GameLevel level) async {
    final introTexts = {
      1: 'Hello explorer. This is Level 1, Recycling Gate. You have found the AR image target and discovered a water bottle. This bottle is made mainly from plastic. If it is clean and empty, it should be recycled instead of thrown away. Recycling helps reduce waste, save resources, and give materials a second life. Now answer three quick questions. You need at least two correct answers to unlock the mission question.',
      2: 'Welcome to Level 2, Forest Bend. You discovered a glowing seed in a damaged forest. Native trees are the key to restoring forests because they belong in this environment naturally. A healthy forest creates oxygen, stops erosion, and shelters wildlife. Now answer three quick questions. You need at least two correct answers to unlock the mission question.',
      3: 'Welcome to Level 3, Solar Crossing. You found a sun orb at a dark crossing. The sun is a renewable energy source that rises every morning and never runs out. Solar power is clean energy that does not harm our environment. Now answer three quick questions. You need at least two correct answers to unlock the mission question.',
      4: 'Welcome to Level 4, Magnet Bridge. You discovered opposite magnets that can rebuild a broken bridge. Magnets have two poles, north and south. Opposite poles attract each other, while the same poles push away. Magnets create an invisible field around them. Now answer three quick questions. You need at least two correct answers to unlock the mission question.',
      5: 'Welcome to Level 5, Planet Core. You found the broken planet core that needs all four fragments to restore. The final habit that heals the planet is reusing and repairing. By using things longer and fixing them instead of throwing them away, we protect resources for future generations. Now answer three quick questions. You need at least two correct answers to unlock the mission question.',
    };

    setState(() {
      _feedback = 'Voice guide started. Listen carefully, then answer the mini quiz.';
    });

    await _tts.speak(introTexts[level.id] ?? '');

    // Auto-transition to mini-quiz after voice guide finishes
    if (mounted) {
      setState(() {
        _miniIntroDone = true;
        _feedback = 'Mini quiz starting. Tap an answer and validate.';
      });
    }
  }

  void _submitMiniAnswer(GameLevel level) {
    if (_miniSelected == null) {
      setState(() {
        _feedback = 'Choose an answer first.';
      });
      return;
    }

    final quizzes = _miniQuizzes[level.id] ?? [];
    if (quizzes.isEmpty) return;

    final current = quizzes[_miniIndex];
    final isCorrect = _miniSelected == current['answer'];
    final hint = current['hint'] as String?;

    setState(() {
      if (isCorrect) {
        _miniCorrect++;
        _feedback = current['explanation'];
      } else {
        _feedback = 'Not quite. ${current['explanation']}';
      }
    });

    // Play voice hint if available
    if (hint != null && hint.isNotEmpty) {
      _tts.speak(hint);
    }

    // Move to next question or finish
    Future.delayed(Duration(milliseconds: hint != null && hint.isNotEmpty ? 2000 : 500), () {
      if (mounted) {
        setState(() {
          if (_miniIndex == 2) {
            _miniFinished = true;
            if (_miniCorrect >= 2) {
              if (level.id == gameLevels.length) {
                final coreReady = _coreSlots.every((slot) => slot);
                _objectActivated = coreReady;
                _feedback = coreReady
                    ? 'Mini quiz passed! The Eco Core is restored. Final question unlocked.'
                    : 'Mini quiz passed! You got $_miniCorrect / 3. Insert the recovered fragments into the Eco Core.';
              } else {
                _objectActivated = true;
                _feedback =
                    'Mini quiz passed! You got $_miniCorrect / 3. Mission question unlocked.';
              }
            } else {
              _feedback =
                  'You got $_miniCorrect / 3. You need at least 2 correct answers. Try again.';
            }
          } else {
            _miniIndex++;
            _miniSelected = null;
          }
        });
      }
    });
  }

  void _retryMiniQuiz() {
    setState(() {
      _miniIndex = 0;
      _miniCorrect = 0;
      _miniSelected = null;
      _miniFinished = false;
      _objectActivated = false;
      _feedback = 'Mini quiz restarted.';
    });
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({required this.text, required this.isWarning});

  final String text;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isWarning ? Color(0xFFFFEBEE) : Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isWarning ? Color(0xFFD32F2F) : Color(0xFF43A047),
          width: 2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isWarning ? Icons.warning_amber_rounded : Icons.check_circle,
            color: isWarning ? Color(0xFFD32F2F) : Color(0xFF2E7D32),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: isWarning ? Color(0xFF9A1B1B) : Color(0xFF1B5E20),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CelebrationOverlay extends StatelessWidget {
  const _CelebrationOverlay({required this.level});

  final GameLevel level;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          color: Colors.black.withOpacity(0.18),
          child: CustomPaint(
            painter: _CelebrationPainter(Color(level.cubeColor)),
            child: Center(
              child: Container(
                padding: EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Color(level.cubeColor), width: 3),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(level.fragmentIcon, size: 52, color: Color(level.cubeColor)),
                    SizedBox(height: 8),
                    Text(
                      'Correct!',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
                    ),
                    SizedBox(height: 4),
                    Text('Opening photo moment...'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CelebrationPainter extends CustomPainter {
  _CelebrationPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [color, Color(0xFFFFC928), Color(0xFF4DD0E1), Color(0xFFFF6B6B)];
    for (var i = 0; i < 48; i++) {
      final paint = Paint()..color = colors[i % colors.length].withOpacity(0.85);
      final x = ((i * 83) % size.width.toInt()).toDouble();
      final y = ((i * 47) % size.height.toInt()).toDouble();
      canvas.drawCircle(Offset(x, y), 4 + (i % 3), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({
    required this.level,
    required this.scanned,
    required this.activated,
    required this.rewardReady,
    required this.onScan,
  });

  final GameLevel level;
  final bool scanned;
  final bool activated;
  final bool rewardReady;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final status = rewardReady
        ? 'Fragment recovered'
        : activated
            ? 'Question unlocked'
            : scanned
                ? 'Object discovered'
                : 'Beacon hidden';

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(level.cubeColor).withOpacity(0.18),
                ),
                child: Icon(level.fragmentIcon, color: Color(level.cubeColor)),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Eco Core Fragment ${level.id}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF537064),
                      ),
                    ),
                    Text(
                      status,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(level.theme, style: TextStyle(color: Color(0xFF51665E))),
          if (!scanned) ...[
            SizedBox(height: 10),
            _TargetClue(level: level),
          ],
          if (!scanned) ...[
            SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: onScan,
              icon: Icon(Icons.camera_alt),
              label: Text('Open Camera Scanner'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 15),
                textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TargetClue extends StatelessWidget {
  const _TargetClue({required this.level});

  final GameLevel level;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Color(level.cubeColor).withOpacity(0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color(level.cubeColor).withOpacity(0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.center_focus_strong, color: Color(level.cubeColor)),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              level.targetClue,
              style: TextStyle(
                color: Color(0xFF35554A),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FinalCoreStage extends StatelessWidget {
  const _FinalCoreStage({
    required this.level,
    required this.slots,
    required this.onTapSlot,
  });

  final GameLevel level;
  final List<bool> slots;
  final ValueChanged<int> onTapSlot;

  @override
  Widget build(BuildContext context) {
    final recoveredScores = GameState.instance.levelScores.take(4).toList();
    final allInserted = slots.every((slot) => slot);

    return Container(
      height: 380,
      decoration: BoxDecoration(
        color: Color(0xFF0C211B),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _ScenePainter(
                color: Color(level.cubeColor),
                isFinal: true,
                activated: allInserted,
              ),
            ),
          ),
          Positioned.fill(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 128,
                  height: 128,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: allInserted ? Color(level.cubeColor) : Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Color(level.cubeColor).withOpacity(0.55),
                        blurRadius: 30,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Icon(
                    allInserted ? Icons.public : Icons.public_off,
                    size: 64,
                    color: allInserted ? Colors.white : Color(level.cubeColor),
                  ),
                ),
                SizedBox(height: 22),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (var i = 0; i < 4; i++)
                      GestureDetector(
                        onTap: recoveredScores[i] > 0 && !slots[i]
                            ? () => onTapSlot(i)
                            : null,
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 180),
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: slots[i]
                                ? Color(gameLevels[i].cubeColor)
                                : recoveredScores[i] > 0
                                    ? Colors.white
                                    : Colors.white24,
                            border: Border.all(color: Colors.white70, width: 2),
                          ),
                          child: Icon(
                            recoveredScores[i] > 0
                                ? gameLevels[i].fragmentIcon
                                : Icons.lock,
                            color: slots[i]
                                ? Colors.white
                                : Color(gameLevels[i].cubeColor),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.42),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white24),
              ),
              child: Text(
                allInserted
                    ? level.clue
                    : 'Tap the recovered fragments in the core slots.',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscoveryStage extends StatelessWidget {
  const _DiscoveryStage({
    required this.level,
    required this.isFinal,
    required this.activated,
    required this.motion,
    required this.onActivate,
  });

  final GameLevel level;
  final bool isFinal;
  final bool activated;
  final Animation<double> motion;
  final VoidCallback onActivate;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: isFinal ? 360 : 310,
      decoration: BoxDecoration(
        color: Color(0xFF0C211B),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _ScenePainter(
                color: Color(level.cubeColor),
                isFinal: isFinal,
                activated: activated,
              ),
            ),
          ),
          if (isFinal)
            _FinalFragments(color: Color(level.cubeColor), activated: activated)
          else
            Center(
              child: GestureDetector(
                onTap: onActivate,
                child: AnimatedBuilder(
                  animation: motion,
                  builder: (_, __) {
                    final lift = math.sin(motion.value * math.pi * 2) * 10;
                    return Transform.translate(
                      offset: Offset(0, lift),
                      child: _ObjectToken(level: level, activated: activated),
                    );
                  },
                ),
              ),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.42),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    activated ? level.clue : level.interactionLabel,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    activated
                        ? 'Mission question unlocked.'
                        : 'Interact with the discovered element.',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
          if (isFinal && !activated)
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(onTap: onActivate),
              ),
            ),
        ],
      ),
    );
  }
}

class _ObjectToken extends StatelessWidget {
  const _ObjectToken({required this.level, required this.activated});

  final GameLevel level;
  final bool activated;

  @override
  Widget build(BuildContext context) {
    if (level.id == 1) {
      return SizedBox(
        width: 190,
        height: 210,
        child: _ObjModelView(
          assetPath: 'assets/models/waterBottle.obj',
          objectNameFilters: ['water', 'cap', 'bottle'],
          label: level.objectName,
          color: Color(level.cubeColor),
          activated: activated,
        ),
      );
    }
    if (level.id == 2) {
      return SizedBox(
        width: 210,
        height: 230,
        child: _ObjModelView(
          assetPath: 'assets/models/plant/leyland_cypress_mobile.obj',
          objectNameFilters: ['trunk', 'leaves'],
          label: level.objectName,
          color: Color(level.cubeColor),
          activated: activated,
        ),
      );
    }
    if (level.id == 3) {
      return SizedBox(
        width: 220,
        height: 220,
        child: _ObjModelView(
          assetPath: 'assets/models/sun/sun_smile.obj',
          objectNameFilters: const [],
          label: level.objectName,
          color: Color(level.cubeColor),
          activated: activated,
        ),
      );
    }
    if (level.id == 4) {
      return SizedBox(
        width: 220,
        height: 220,
        child: _ObjModelView(
          assetPath: 'assets/models/magnet/magnet.obj',
          objectNameFilters: const [],
          label: level.objectName,
          color: Color(level.cubeColor),
          activated: activated,
        ),
      );
    }

    return Container(
      width: 136,
      height: 136,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: activated ? Color(level.cubeColor) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(level.cubeColor).withOpacity(0.55),
            blurRadius: 30,
            spreadRadius: 3,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            level.primaryIcon,
            size: 56,
            color: activated ? Colors.white : Color(level.cubeColor),
          ),
          SizedBox(height: 6),
          Text(
            level.objectName,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: activated ? Colors.white : Color(0xFF173B2F),
              fontWeight: FontWeight.w900,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _ObjModelView extends StatefulWidget {
  const _ObjModelView({
    required this.assetPath,
    required this.objectNameFilters,
    required this.label,
    required this.color,
    required this.activated,
  });

  final String assetPath;
  final List<String> objectNameFilters;
  final String label;
  final Color color;
  final bool activated;

  @override
  State<_ObjModelView> createState() => _ObjModelViewState();
}

class _ObjModelViewState extends State<_ObjModelView>
    with SingleTickerProviderStateMixin {
  late final Future<_ObjMesh> _mesh;
  late final AnimationController _spin;

  @override
  void initState() {
    super.initState();
    _mesh = _ObjMesh.load(
      widget.assetPath,
      objectNameFilters: widget.objectNameFilters,
    );
    _spin = AnimationController(
      vsync: this,
      duration: Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_ObjMesh>(
      future: _mesh,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(
            child: CircularProgressIndicator(color: widget.color),
          );
        }

        return AnimatedBuilder(
          animation: _spin,
          builder: (_, __) {
            return CustomPaint(
              painter: _ObjMeshPainter(
                mesh: snapshot.data!,
                progress: _spin.value,
                color: widget.color,
                activated: widget.activated,
                label: widget.label,
              ),
              child: Container(),
            );
          },
        );
      },
    );
  }
}

class _ObjMesh {
  _ObjMesh(this.vertices, this.faces);

  final List<_Vec3> vertices;
  final List<_ObjFace> faces;

  static Future<_ObjMesh> load(
    String assetPath, {
    List<String> objectNameFilters = const [],
  }) async {
    final source = await rootBundle.loadString(assetPath);
    final allVertices = <_Vec3>[];
    final selectedFaces = <_ObjFace>[];
    var currentObject = '';

    bool shouldIncludeCurrentObject() {
      if (objectNameFilters.isEmpty) return true;
      final normalized = currentObject.toLowerCase();
      return objectNameFilters.any(normalized.contains);
    }

    for (final rawLine in source.split('\n')) {
      final line = rawLine.trim();
      if (line.startsWith('o ') || line.startsWith('g ')) {
        currentObject = line.substring(2).trim();
      } else if (line.startsWith('v ')) {
        final parts = line.split(RegExp(r'\s+'));
        if (parts.length >= 4) {
          allVertices.add(
            _Vec3(
              double.parse(parts[1]),
              double.parse(parts[2]),
              double.parse(parts[3]),
            ),
          );
        }
      } else if (line.startsWith('f ') && shouldIncludeCurrentObject()) {
        final indices = <int>[];
        for (final part in line.split(RegExp(r'\s+')).skip(1)) {
          final vertexIndex = int.tryParse(part.split('/').first);
          if (vertexIndex != null) {
            indices.add(vertexIndex - 1);
          }
        }
        if (indices.length >= 3) {
          selectedFaces.add(_ObjFace(indices, currentObject));
        }
      }
    }

    final remappedVertices = <_Vec3>[];
    final indexMap = <int, int>{};
    final remappedFaces = <_ObjFace>[];

    for (final face in selectedFaces) {
      final remappedFace = <int>[];
      for (final oldIndex in face.indices) {
        if (oldIndex < 0 || oldIndex >= allVertices.length) continue;
        final newIndex = indexMap.putIfAbsent(oldIndex, () {
          remappedVertices.add(allVertices[oldIndex]);
          return remappedVertices.length - 1;
        });
        remappedFace.add(newIndex);
      }
      if (remappedFace.length >= 3) {
        remappedFaces.add(_ObjFace(remappedFace, face.objectName));
      }
    }

    if (remappedVertices.isEmpty) {
      return _ObjMesh(allVertices, selectedFaces);
    }

    return _ObjMesh(remappedVertices, remappedFaces);
  }
}

class _ObjFace {
  const _ObjFace(this.indices, this.objectName);

  final List<int> indices;
  final String objectName;
}

class _ObjMeshPainter extends CustomPainter {
  _ObjMeshPainter({
    required this.mesh,
    required this.progress,
    required this.color,
    required this.activated,
    required this.label,
  });

  final _ObjMesh mesh;
  final double progress;
  final Color color;
  final bool activated;
  final String label;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = _Bounds.from(mesh.vertices);
    final center = bounds.center;
    final angle = progress * math.pi * 2;
    final rawPoints = <Offset>[];

    for (final vertex in mesh.vertices) {
      final x = vertex.x - center.x;
      final y = vertex.y - center.y;
      final z = vertex.z - center.z;
      final rx = x * math.cos(angle) - z * math.sin(angle);
      final rz = x * math.sin(angle) + z * math.cos(angle);
      final perspective = 1.0 / (1.0 + (rz / 780.0));
      rawPoints.add(
        Offset(
          rx * perspective,
          -y * perspective,
        ),
      );
    }

    var minX = double.infinity;
    var maxX = -double.infinity;
    var minY = double.infinity;
    var maxY = -double.infinity;
    for (final point in rawPoints) {
      minX = math.min(minX, point.dx);
      maxX = math.max(maxX, point.dx);
      minY = math.min(minY, point.dy);
      maxY = math.max(maxY, point.dy);
    }

    final rawWidth = math.max(1.0, maxX - minX);
    final rawHeight = math.max(1.0, maxY - minY);
    final availableHeight = size.height - 34;
    final scale = math.min(
      size.width * 0.84 / rawWidth,
      availableHeight * 0.86 / rawHeight,
    );
    final rawCenter = Offset((minX + maxX) / 2, (minY + maxY) / 2);
    final screenCenter = Offset(size.width / 2, availableHeight / 2 + 4);
    final points = rawPoints
        .map((point) => screenCenter + (point - rawCenter) * scale)
        .toList();

    final glow = Paint()
      ..color = color.withOpacity(activated ? 0.36 : 0.22)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 22);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.88),
        width: size.width * 0.76,
        height: 28,
      ),
      glow,
    );

    final facePaint = Paint()
      ..color = color.withOpacity(activated ? 0.15 : 0.09)
      ..style = PaintingStyle.fill;
    final linePaint = Paint()
      ..color = activated ? Colors.white : color
      ..style = PaintingStyle.stroke
      ..strokeWidth = activated ? 1.15 : 0.9;

    for (var i = 0; i < mesh.faces.length; i++) {
      final face = mesh.faces[i];
      if (face.indices.any((index) => index < 0 || index >= points.length)) {
        continue;
      }

      final material = _BottleMaterial.fromObjectName(face.objectName, color);
      facePaint.color = material.fill;
      linePaint.color = material.stroke;
      linePaint.strokeWidth = material.strokeWidth;

      final path = Path()
        ..moveTo(points[face.indices.first].dx, points[face.indices.first].dy);
      for (final index in face.indices.skip(1)) {
        path.lineTo(points[index].dx, points[index].dy);
      }
      path.close();
      canvas.drawPath(path, facePaint);
      canvas.drawPath(path, linePaint);
    }

    final labelPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 13,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width);
    labelPainter.paint(
      canvas,
      Offset((size.width - labelPainter.width) / 2, size.height - 22),
    );
  }

  @override
  bool shouldRepaint(covariant _ObjMeshPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.mesh != mesh ||
        oldDelegate.color != color ||
        oldDelegate.activated != activated ||
        oldDelegate.label != label;
  }
}

class _BottleMaterial {
  const _BottleMaterial({
    required this.fill,
    required this.stroke,
    required this.strokeWidth,
  });

  final Color fill;
  final Color stroke;
  final double strokeWidth;

  static _BottleMaterial fromObjectName(String name, Color accent) {
    final lower = name.toLowerCase();
    if (lower.contains('water')) {
      return _BottleMaterial(
        fill: Color(0xFF42C7FF).withOpacity(0.34),
        stroke: Color(0xFF9DEBFF).withOpacity(0.95),
        strokeWidth: 0.75,
      );
    }
    if (lower.contains('cap')) {
      return _BottleMaterial(
        fill: Colors.white.withOpacity(0.86),
        stroke: Color(0xFFEAF6FF),
        strokeWidth: 0.95,
      );
    }
    if (lower.contains('bottle')) {
      return _BottleMaterial(
        fill: Color(0xFFBDEEFF).withOpacity(0.22),
        stroke: Color(0xFFDCF8FF).withOpacity(0.9),
        strokeWidth: 0.75,
      );
    }
    if (lower.contains('trunk')) {
      return _BottleMaterial(
        fill: Color(0xFF7B4A26).withOpacity(0.88),
        stroke: Color(0xFFFFD0A3).withOpacity(0.65),
        strokeWidth: 0.7,
      );
    }
    if (lower.contains('leaves')) {
      return _BottleMaterial(
        fill: Color(0xFF2E8B57).withOpacity(0.86),
        stroke: Color(0xFFA7F0B8).withOpacity(0.75),
        strokeWidth: 0.65,
      );
    }
    if (accent.value == 0xFFFFCA28) {
      return _BottleMaterial(
        fill: Color(0xFFFFC928).withOpacity(0.82),
        stroke: Color(0xFFFFF2A6).withOpacity(0.95),
        strokeWidth: 0.78,
      );
    }
    if (accent.value == 0xFFAB47BC) {
      return _BottleMaterial(
        fill: Color(0xFFE53935).withOpacity(0.74),
        stroke: Color(0xFF90CAF9).withOpacity(0.92),
        strokeWidth: 0.95,
      );
    }
    return _BottleMaterial(
      fill: accent.withOpacity(0.14),
      stroke: Colors.white.withOpacity(0.82),
      strokeWidth: 0.8,
    );
  }
}

class _Vec3 {
  const _Vec3(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;
}

class _Bounds {
  _Bounds({
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
    required this.minZ,
    required this.maxZ,
  });

  final double minX;
  final double maxX;
  final double minY;
  final double maxY;
  final double minZ;
  final double maxZ;

  double get width => math.max(1, maxX - minX);
  double get height => math.max(1, maxY - minY);
  _Vec3 get center => _Vec3(
        (minX + maxX) / 2,
        (minY + maxY) / 2,
        (minZ + maxZ) / 2,
      );

  static _Bounds from(List<_Vec3> vertices) {
    var minX = double.infinity;
    var maxX = -double.infinity;
    var minY = double.infinity;
    var maxY = -double.infinity;
    var minZ = double.infinity;
    var maxZ = -double.infinity;

    for (final vertex in vertices) {
      minX = math.min(minX, vertex.x);
      maxX = math.max(maxX, vertex.x);
      minY = math.min(minY, vertex.y);
      maxY = math.max(maxY, vertex.y);
      minZ = math.min(minZ, vertex.z);
      maxZ = math.max(maxZ, vertex.z);
    }

    return _Bounds(
      minX: minX,
      maxX: maxX,
      minY: minY,
      maxY: maxY,
      minZ: minZ,
      maxZ: maxZ,
    );
  }
}

class _FinalFragments extends StatelessWidget {
  const _FinalFragments({required this.color, required this.activated});

  final Color color;
  final bool activated;

  @override
  Widget build(BuildContext context) {
    final recovered = GameState.instance.levelScores.take(4).toList();
    return Positioned.fill(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 128,
            height: 128,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: activated ? color : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.55),
                  blurRadius: 30,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Icon(
              activated ? Icons.public : Icons.public_off,
              size: 64,
              color: activated ? Colors.white : color,
            ),
          ),
          SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < 4; i++)
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: recovered[i] > 0
                        ? Color(gameLevels[i].cubeColor)
                        : Colors.white24,
                    border: Border.all(color: Colors.white54),
                  ),
                  child: Icon(
                    recovered[i] > 0 ? gameLevels[i].fragmentIcon : Icons.lock,
                    color: Colors.white,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.level,
    required this.prompt,
    required this.selected,
    required this.wrongOption,
    required this.onSelected,
    required this.onSubmit,
  });

  final GameLevel level;
  final String prompt;
  final String? selected;
  final String? wrongOption;
  final ValueChanged<String> onSelected;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color(level.cubeColor), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            prompt,
            style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF173B2F),
                ),
          ),
          SizedBox(height: 12),
          ...level.options.map(
            (option) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: wrongOption == option
                        ? Color(0xFFD32F2F)
                        : Colors.transparent,
                    width: 2,
                  ),
                  color: wrongOption == option ? Color(0xFFFFEBEE) : null,
                ),
                child: ChoiceChip(
                  avatar: wrongOption == option
                      ? Icon(
                          Icons.warning_amber_rounded,
                          color: Color(0xFFD32F2F),
                          size: 18,
                        )
                      : null,
                  label: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      option,
                      style: TextStyle(
                        color: wrongOption == option
                            ? Color(0xFF9A1B1B)
                            : null,
                        fontWeight:
                            wrongOption == option ? FontWeight.w900 : null,
                      ),
                    ),
                  ),
                  selected: selected == option,
                  onSelected: (_) => onSelected(option),
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  selectedColor: wrongOption == option
                      ? Color(0xFFFFCDD2)
                      : Color(level.cubeColor).withOpacity(0.22),
                ),
              ),
            ),
          ),
          SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: onSubmit,
            icon: Icon(Icons.auto_awesome),
            label: Text('Check Answer'),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _Level1MiniQuizCard extends StatelessWidget {
  const _Level1MiniQuizCard({
    required this.question,
    required this.options,
    required this.selected,
    required this.index,
    required this.correctCount,
    required this.onSelected,
    required this.onSubmit,
    required this.onRetry,
    required this.finished,
  });

  final String question;
  final List<String> options;
  final String? selected;
  final int index;
  final int correctCount;
  final ValueChanged<String> onSelected;
  final VoidCallback onSubmit;
  final VoidCallback onRetry;
  final bool finished;

  @override
  Widget build(BuildContext context) {
    final failed = finished && correctCount < 2;

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color(0xFF43A047), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Question ${index + 1} / 3: $question',
            style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF173B2F),
                ),
          ),
          SizedBox(height: 12),
          if (!finished) ...[
            ...options.map(
              (option) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ChoiceChip(
                  label: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(option),
                  ),
                  selected: selected == option,
                  onSelected: (_) => onSelected(option),
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  selectedColor: Color(0xFF43A047).withOpacity(0.22),
                ),
              ),
            ),
            SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: onSubmit,
              icon: Icon(Icons.check_circle),
              label: Text('Validate Mini Answer'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ] else if (failed) ...[
            Text(
              'You need at least 2 correct answers to unlock the mission question.',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: Icon(Icons.refresh),
              label: Text('Try Mini Quiz Again'),
            ),
          ] else ...[
            Text(
              'Mini quiz passed. Continue the mission.',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ],
        ],
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter({
    required this.color,
    required this.isFinal,
    required this.activated,
  });

  final Color color;
  final bool isFinal;
  final bool activated;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withOpacity(activated ? 0.42 : 0.18),
          Color(0xFF07120F),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bg);

    final ground = Paint()..color = Colors.white.withOpacity(0.08);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.63),
        width: size.width * 0.72,
        height: 70,
      ),
      ground,
    );

    final sparkle = Paint()..color = Colors.white.withOpacity(0.28);
    for (var i = 0; i < 18; i++) {
      final x = ((i * 73) % size.width.toInt()).toDouble();
      final y = 24 + ((i * 47) % (size.height * 0.44).toInt()).toDouble();
      canvas.drawCircle(Offset(x, y), i.isEven ? 2.4 : 1.4, sparkle);
    }

    if (isFinal) {
      final crack = Paint()
        ..color = activated ? Colors.white.withOpacity(0.18) : color.withOpacity(0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4;
      final path = Path()
        ..moveTo(size.width * 0.45, size.height * 0.24)
        ..lineTo(size.width * 0.55, size.height * 0.34)
        ..lineTo(size.width * 0.49, size.height * 0.45)
        ..lineTo(size.width * 0.58, size.height * 0.58);
      canvas.drawPath(path, crack);
    }
  }

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.isFinal != isFinal ||
        oldDelegate.activated != activated;
  }
}
