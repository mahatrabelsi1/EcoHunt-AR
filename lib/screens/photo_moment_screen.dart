import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../data/levels.dart';
import '../services/game_state.dart';

class PhotoMomentScreen extends StatefulWidget {
  @override
  State<PhotoMomentScreen> createState() => _PhotoMomentScreenState();
}

class _PhotoMomentScreenState extends State<PhotoMomentScreen> {
  late final MobileScannerController _cameraController;
  bool _summaryShown = false;

  @override
  void initState() {
    super.initState();
    _cameraController = MobileScannerController(facing: CameraFacing.front);
  }

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments;
    final levelId = _levelIdFromArgs(args);
    final wrongAttempts = _wrongAttemptsFromArgs(args);
    final level = gameLevels[levelId - 1];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _cameraController,
            fit: BoxFit.cover,
            allowDuplicates: true,
            onDetect: (_, __) {},
          ),
          Container(color: Colors.black.withOpacity(0.12)),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    children: [
                      _RoundIcon(
                        icon: Icons.arrow_back,
                        onPressed: () => Navigator.pop(context),
                      ),
                      Spacer(),
                      _RoundIcon(
                        icon: Icons.cameraswitch,
                        onPressed: () => _cameraController.switchCamera(),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: _PhotoElementOverlay(level: level),
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(16, 14, 16, 18),
                  decoration: BoxDecoration(
                    color: Color(0xFF081D18).withOpacity(0.94),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Photo Moment',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Stand with ${level.objectName}. Press the button when the moment looks good.',
                        style: TextStyle(color: Colors.white70),
                      ),
                      SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed:
                            _summaryShown ? null : () => _complete(level, wrongAttempts),
                        icon: Icon(Icons.photo_camera),
                        label: Text('Capture Moment'),
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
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

  int _wrongAttemptsFromArgs(Object? args) {
    if (args is Map && args['wrongAttempts'] is int) {
      return math.max(0, args['wrongAttempts'] as int);
    }
    return 0;
  }

  void _complete(GameLevel level, int wrongAttempts) {
    if (_summaryShown) return;
    _summaryShown = true;
    final levelScore = math.max(40, 100 - wrongAttempts * 15);
    GameState.instance.completeLevel(level.id, levelScore);
    final totalScore =
        GameState.instance.levelScores.fold<int>(0, (sum, score) => sum + score * 10);
    final completed = GameState.instance.completedLevels();
    final stars = GameState.instance.levelScores
        .fold<int>(0, (sum, score) => sum + _starsForScore(score));

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text('${level.fragmentName} Acquired'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(level.fragmentIcon, size: 58, color: Color(level.cubeColor)),
            SizedBox(height: 12),
            _SummaryRow(label: 'Wrong tries', value: '$wrongAttempts'),
            _SummaryRow(label: 'Level score', value: '$levelScore%'),
            _SummaryRow(label: 'Level stars', value: '${_starsForScore(levelScore)} / 3'),
            _SummaryRow(label: 'Total score', value: '$totalScore pts'),
            _SummaryRow(label: 'Total stars', value: '$stars / 15'),
            _SummaryRow(label: 'Progress', value: '$completed / ${gameLevels.length}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (level.id == gameLevels.length) {
                Navigator.pushReplacementNamed(context, '/result');
              } else {
                Navigator.pushReplacementNamed(context, '/map');
              }
            },
            child: Text(level.id == gameLevels.length ? 'Final Report' : 'Next Level'),
          ),
        ],
      ),
    );
  }
}

class _PhotoElementOverlay extends StatelessWidget {
  const _PhotoElementOverlay({required this.level});

  final GameLevel level;

  @override
  Widget build(BuildContext context) {
    if (level.id == 1) {
      return Container(
        width: 230,
        height: 270,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Color(level.cubeColor).withOpacity(0.45),
              blurRadius: 38,
              spreadRadius: 4,
            ),
          ],
        ),
        child: _ObjModelView(
          assetPath: 'assets/models/waterBottle.obj',
          objectNameFilters: ['water', 'cap', 'bottle'],
          color: Color(level.cubeColor),
        ),
      );
    }
    if (level.id == 2) {
      return Container(
        width: 250,
        height: 300,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Color(level.cubeColor).withOpacity(0.45),
              blurRadius: 38,
              spreadRadius: 4,
            ),
          ],
        ),
        child: _ObjModelView(
          assetPath: 'assets/models/plant/leyland_cypress_mobile.obj',
          objectNameFilters: ['trunk', 'leaves'],
          color: Color(level.cubeColor),
        ),
      );
    }
    if (level.id == 3) {
      return Container(
        width: 250,
        height: 250,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Color(level.cubeColor).withOpacity(0.55),
              blurRadius: 42,
              spreadRadius: 7,
            ),
          ],
        ),
        child: _ObjModelView(
          assetPath: 'assets/models/sun/sun_smile.obj',
          objectNameFilters: const [],
          color: Color(level.cubeColor),
        ),
      );
    }
    if (level.id == 4) {
      return Container(
        width: 250,
        height: 250,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Color(level.cubeColor).withOpacity(0.55),
              blurRadius: 42,
              spreadRadius: 7,
            ),
          ],
        ),
        child: _ObjModelView(
          assetPath: 'assets/models/magnet/magnet.obj',
          objectNameFilters: const [],
          color: Color(level.cubeColor),
        ),
      );
    }

    return Container(
      width: 180,
      height: 180,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Color(level.cubeColor).withOpacity(0.28),
        border: Border.all(color: Colors.white.withOpacity(0.86), width: 3),
        boxShadow: [
          BoxShadow(
            color: Color(level.cubeColor).withOpacity(0.55),
            blurRadius: 36,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(level.primaryIcon, color: Colors.white, size: 72),
          SizedBox(height: 8),
          Text(
            level.objectName,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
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
    required this.color,
  });

  final String assetPath;
  final List<String> objectNameFilters;
  final Color color;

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
          if (vertexIndex != null) indices.add(vertexIndex - 1);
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
  });

  final _ObjMesh mesh;
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (mesh.vertices.isEmpty || mesh.faces.isEmpty) return;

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
      rawPoints.add(Offset(rx * perspective, -y * perspective));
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
    final scale = math.min(size.width * 0.9 / rawWidth, size.height * 0.9 / rawHeight);
    final rawCenter = Offset((minX + maxX) / 2, (minY + maxY) / 2);
    final screenCenter = Offset(size.width / 2, size.height / 2);
    final points = rawPoints
        .map((point) => screenCenter + (point - rawCenter) * scale)
        .toList();

    final glow = Paint()
      ..color = color.withOpacity(0.36)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 24);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.88),
        width: size.width * 0.74,
        height: 32,
      ),
      glow,
    );

    final facePaint = Paint()..style = PaintingStyle.fill;
    final linePaint = Paint()..style = PaintingStyle.stroke;

    for (final face in mesh.faces) {
      if (face.indices.any((index) => index < 0 || index >= points.length)) continue;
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
  }

  @override
  bool shouldRepaint(covariant _ObjMeshPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.mesh != mesh ||
        oldDelegate.color != color;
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
        fill: Colors.white.withOpacity(0.88),
        stroke: Color(0xFFEAF6FF),
        strokeWidth: 0.95,
      );
    }
    if (lower.contains('bottle')) {
      return _BottleMaterial(
        fill: Color(0xFFBDEEFF).withOpacity(0.24),
        stroke: Color(0xFFDCF8FF).withOpacity(0.95),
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
      fill: accent.withOpacity(0.18),
      stroke: Colors.white.withOpacity(0.86),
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
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

int _starsForScore(int score) {
  if (score <= 0) return 0;
  if (score < 65) return 1;
  if (score < 90) return 2;
  return 3;
}
