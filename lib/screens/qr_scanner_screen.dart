import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../data/levels.dart';
import '../services/game_state.dart';

class QRScannerScreen extends StatefulWidget {
  @override
  _QRScannerScreenState createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  late final MobileScannerController _scannerController;
  double _scanProgress = 0;
  bool _targetLocked = false;
  int _selectedLevel = 1;
  bool _loadedRouteLevel = false;
  String _scanMessage = 'Waiting for EcoHunt target...';

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController(facing: CameraFacing.back);
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  void _openLevel() {
    if (!GameState.instance.isLevelUnlocked(_selectedLevel)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Level $_selectedLevel is locked on the map.')),
      );
      return;
    }
    if (!GameState.instance.isRealWorldMissionValidated(_selectedLevel)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Complete the real-world mission before scanning this Eco Target.',
          ),
        ),
      );
      Navigator.pushReplacementNamed(
        context,
        '/mission-task',
        arguments: _selectedLevel,
      );
      return;
    }
    Navigator.pushReplacementNamed(
      context,
      '/level',
      arguments: {
        'levelId': _selectedLevel,
        'scanned': true,
      },
    );
  }

  void _resetScan() {
    setState(() {
      _targetLocked = false;
      _scanProgress = 0;
      _scanMessage = 'Waiting for Level $_selectedLevel target...';
    });
  }

  void _handleDetection(Barcode barcode) {
    if (_targetLocked) return;

    final value = (barcode.rawValue ?? '').trim().toUpperCase();
    if (value == _targetCodeFor(_selectedLevel)) {
      setState(() {
        _scanProgress = 1;
        _targetLocked = true;
        _scanMessage = 'Level $_selectedLevel target captured. Opening object...';
      });
      Future.delayed(Duration(milliseconds: 350), () {
        if (mounted) _openLevel();
      });
      return;
    }

    if (value.isNotEmpty) {
      setState(() {
        _scanMessage = 'Different target seen. Aim at Level $_selectedLevel target.';
      });
    }
  }

  String _targetCodeFor(int levelId) {
    return 'ECOHUNTAR$levelId';
  }

  @override
  Widget build(BuildContext context) {
    if (!_loadedRouteLevel) {
      final routeLevel = ModalRoute.of(context)!.settings.arguments as int?;
      if (routeLevel != null) {
        _selectedLevel = routeLevel.clamp(1, gameLevels.length);
      }
      _loadedRouteLevel = true;
    }
    final level = gameLevels[_selectedLevel - 1];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _scannerController,
            fit: BoxFit.cover,
            allowDuplicates: true,
            onDetect: (barcode, __) => _handleDetection(barcode),
          ),
          Container(color: Colors.black.withOpacity(0.18)),
          SafeArea(
            child: Column(
              children: [
                _TopBar(
                  onBack: () => Navigator.pop(context),
                  onTorch: () => _scannerController.toggleTorch(),
                  onCamera: () => _scannerController.switchCamera(),
                ),
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 0.78,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 28),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            _TargetFrame(
                              progress: _scanProgress,
                              locked: _targetLocked,
                              targetCode: _targetCodeFor(_selectedLevel),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                _BottomPanel(
                  level: level,
                  locked: _targetLocked,
                  selectedLevel: _selectedLevel,
                  onLevelChanged: (value) {
                    setState(() {
                      _selectedLevel = value;
                      _targetLocked = false;
                      _scanProgress = 0;
                    });
                  },
                  onReset: _resetScan,
                  onOpen: _openLevel,
                  scanMessage: _scanMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.onBack,
    required this.onTorch,
    required this.onCamera,
  });

  final VoidCallback onBack;
  final VoidCallback onTorch;
  final VoidCallback onCamera;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: [
          _RoundIcon(icon: Icons.arrow_back, onPressed: onBack),
          Spacer(),
          _RoundIcon(icon: Icons.flash_on, onPressed: onTorch),
          SizedBox(width: 8),
          _RoundIcon(icon: Icons.cameraswitch, onPressed: onCamera),
        ],
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(0.46),
      shape: CircleBorder(),
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        onPressed: onPressed,
        tooltip: icon == Icons.flash_on ? 'Torch' : 'Camera control',
      ),
    );
  }
}

class _TargetFrame extends StatelessWidget {
  const _TargetFrame({
    required this.progress,
    required this.locked,
    required this.targetCode,
  });

  final double progress;
  final bool locked;
  final String targetCode;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TargetFramePainter(progress: progress, locked: locked),
      child: Center(
        child: AnimatedOpacity(
          duration: Duration(milliseconds: 220),
          opacity: locked ? 0 : 0.92,
          child: Container(
            width: 170,
            padding: EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.46),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white54),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.filter_center_focus, color: Colors.white, size: 38),
                SizedBox(height: 8),
                Text(
                  'Scan EcoHunt target',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  targetCode,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({
    required this.level,
    required this.locked,
    required this.selectedLevel,
    required this.onLevelChanged,
    required this.onReset,
    required this.onOpen,
    required this.scanMessage,
  });

  final GameLevel level;
  final bool locked;
  final int selectedLevel;
  final ValueChanged<int> onLevelChanged;
  final VoidCallback onReset;
  final VoidCallback onOpen;
  final String scanMessage;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, 14, 16, 18),
      decoration: BoxDecoration(
        color: Color(0xFF081D18).withOpacity(0.94),
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                locked ? Icons.center_focus_strong : Icons.image_search,
                color: locked ? Color(0xFF78F0A2) : Colors.white70,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  locked
                      ? 'Target detected'
                      : 'Aim the camera at the target image',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            locked
                ? 'Opening Level ${level.id}: ${level.title}.'
                : '$scanMessage Scan the ${level.title} Eco Target on another screen or printed paper.',
            style: TextStyle(color: Colors.white70),
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: selectedLevel,
                  dropdownColor: Color(0xFF102A23),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.10),
                    border: OutlineInputBorder(),
                  ),
                  style: TextStyle(color: Colors.white),
                  items: [
                    for (final item in gameLevels)
                      DropdownMenuItem(
                        value: item.id,
                        child: Text('Level ${item.id}: ${item.title}'),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) onLevelChanged(value);
                  },
                ),
              ),
              SizedBox(width: 8),
              IconButton(
                onPressed: onReset,
                icon: Icon(Icons.refresh, color: Colors.white),
                tooltip: 'Scan again',
              ),
              ElevatedButton(
                onPressed: locked ? onOpen : null,
                child: Text('Open'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TargetFramePainter extends CustomPainter {
  _TargetFramePainter({required this.progress, required this.locked});

  final double progress;
  final bool locked;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(12, 12, size.width - 24, size.height - 24);
    final framePaint = Paint()
      ..color = locked ? Color(0xFF78F0A2) : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final bgPaint = Paint()
      ..color = Colors.black.withOpacity(0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(14)),
      bgPaint,
    );

    final corner = 54.0;
    final path = Path()
      ..moveTo(rect.left, rect.top + corner)
      ..lineTo(rect.left, rect.top)
      ..lineTo(rect.left + corner, rect.top)
      ..moveTo(rect.right - corner, rect.top)
      ..lineTo(rect.right, rect.top)
      ..lineTo(rect.right, rect.top + corner)
      ..moveTo(rect.right, rect.bottom - corner)
      ..lineTo(rect.right, rect.bottom)
      ..lineTo(rect.right - corner, rect.bottom)
      ..moveTo(rect.left + corner, rect.bottom)
      ..lineTo(rect.left, rect.bottom)
      ..lineTo(rect.left, rect.bottom - corner);
    canvas.drawPath(path, framePaint);

    final ringRect = Rect.fromCircle(
      center: rect.center,
      radius: math.min(rect.width, rect.height) * 0.38,
    );
    canvas.drawArc(
      ringRect,
      -math.pi / 2,
      progress * math.pi * 2,
      false,
      Paint()
        ..color = locked ? Color(0xFF78F0A2) : Color(0xFFFFD05C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _TargetFramePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.locked != locked;
  }
}
