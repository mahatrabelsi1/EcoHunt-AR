import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class WizardIntroScreen extends StatefulWidget {
  @override
  _WizardIntroScreenState createState() => _WizardIntroScreenState();
}

class _WizardIntroScreenState extends State<WizardIntroScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;
  late final FlutterTts _tts;

  static const _speech =
      'Hello Eco Warrior. Welcome to EcoHunt AR. This adventure takes place in two worlds. '
      'The first world is the real world. There, you will complete environmental missions '
      'and scientific challenges. The second world is the Eco World. By scanning Eco Targets, '
      'you will unlock knowledge, collect Eco Fragments, and restore the Eco Core. '
      'Your mission is to save the planet. I will guide you throughout your adventure. '
      'Are you ready?';

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3),
    )..repeat();
    _tts = FlutterTts();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(1.30);
    _tts.setPitch(1.05);
    _tts.speak(_speech);
  }

  @override
  void dispose() {
    _tts.stop();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF102A23), Color(0xFF1B6F53)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(22),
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
                SizedBox(height: 10),
                Text(
                  'Two worlds. Five fragments. One planet core.',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                Expanded(
                  child: Center(
                    child: AnimatedBuilder(
                      animation: _floatController,
                      builder: (context, child) {
                        final t = _floatController.value * math.pi * 2;
                        return Transform.translate(
                          offset: Offset(0, math.sin(t) * 14),
                          child: Transform.rotate(
                            angle: math.sin(t) * 0.035,
                            child: child,
                          ),
                        );
                      },
                      child: _WizardAvatar(),
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.94),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'I will guide you through real missions, Eco Target scans, science clues, and the final Eco Core restoration.',
                    style: TextStyle(
                      color: Color(0xFF173B2F),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    _tts.stop();
                    Navigator.pushReplacementNamed(context, '/age');
                  },
                  icon: Icon(Icons.explore),
                  label: Text('Start Journey'),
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
      ),
    );
  }
}

class _WizardAvatar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(210, 250),
      painter: _WizardPainter(),
    );
  }
}

class _WizardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final glow = Paint()
      ..color = Color(0xFF8AF0B0).withOpacity(0.28)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 28);
    canvas.drawCircle(center, 92, glow);

    final robe = Paint()..color = Color(0xFF2DD486);
    final robePath = Path()
      ..moveTo(center.dx, 48)
      ..quadraticBezierTo(size.width * 0.18, 118, 46, 218)
      ..lineTo(size.width - 46, 218)
      ..quadraticBezierTo(size.width * 0.82, 118, center.dx, 48)
      ..close();
    canvas.drawPath(robePath, robe);

    final face = Paint()..color = Color(0xFFFFD9B3);
    canvas.drawCircle(Offset(center.dx, 92), 36, face);

    final hat = Paint()..color = Color(0xFF174B35);
    final hatPath = Path()
      ..moveTo(center.dx, 8)
      ..lineTo(center.dx - 48, 74)
      ..lineTo(center.dx + 48, 74)
      ..close();
    canvas.drawPath(hatPath, hat);

    final brim = Paint()..color = Color(0xFF0D3225);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(center.dx, 74), width: 112, height: 18),
        Radius.circular(9),
      ),
      brim,
    );

    final eye = Paint()..color = Color(0xFF102A23);
    canvas.drawCircle(Offset(center.dx - 12, 88), 4, eye);
    canvas.drawCircle(Offset(center.dx + 12, 88), 4, eye);

    final wand = Paint()
      ..color = Color(0xFFFFD05C)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(size.width - 55, 118), Offset(size.width - 24, 68), wand);
    canvas.drawCircle(Offset(size.width - 22, 64), 7, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
