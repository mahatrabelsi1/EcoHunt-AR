import 'package:flutter/material.dart';
import '../services/game_state.dart';

class RecyclingChallenge extends StatefulWidget {
  @override
  _RecyclingChallengeState createState() => _RecyclingChallengeState();
}

class _RecyclingChallengeState extends State<RecyclingChallenge> {
  // Example items and their correct bins
  final items = [
    {'name': 'Water Bottle', 'type': 'Plastic'},
    {'name': 'Glass Jar', 'type': 'Glass'},
    {'name': 'Newspaper', 'type': 'Paper'},
    {'name': 'Soda Can', 'type': 'Metal'},
    {'name': 'Battery', 'type': 'Battery'},
    {'name': 'Old Phone', 'type': 'E-waste'},
    {'name': 'Pizza Box', 'type': 'Pizza Box'},
  ];

  final cadetBins = ['Plastic', 'Glass', 'Paper', 'Metal'];
  final engineerBins = ['Plastic', 'Glass', 'Paper', 'Metal', 'Battery', 'E-waste', 'Pizza Box'];

  Map<String, String?> placed = {};

  @override
  void initState() {
    super.initState();
    placed = {for (var it in items) it['name']!: null};
  }

  void _finish() {
    final gs = GameState.instance;
    final correct = placed.entries.where((e) => e.value ==
        items.firstWhere((it) => it['name'] == e.key)['type']).length;
    final score = ((correct / placed.length) * 100).round();
    gs.scores.recycling = score;
    Navigator.pushNamed(context, '/result');
  }

  @override
  Widget build(BuildContext context) {
    final isEngineer = GameState.instance.player?.levelKey == 'engineer';
    final bins = isEngineer ? engineerBins : cadetBins;
    return Scaffold(
      appBar: AppBar(title: Text('Recycling Crisis')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text('Drag the items into correct bins', style: TextStyle(fontSize: 16)),
            SizedBox(height: 8),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: ListView(
                      children: items.map((it) {
                        final name = it['name']!;
                        return Draggable<String>(
                          data: name,
                          feedback: Material(
                            child: Container(
                                padding: EdgeInsets.all(8), color: Colors.green[200], child: Text(name)),
                          ),
                          childWhenDragging: Opacity(opacity: 0.4, child: ListTile(title: Text(name))),
                          child: ListTile(title: Text(name)),
                        );
                      }).toList(),
                    ),
                  ),
                  VerticalDivider(),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      childAspectRatio: 3,
                      children: bins.map((bin) {
                        return DragTarget<String>(
                          onAccept: (data) {
                            setState(() {
                              placed[data] = bin;
                            });
                            if (isEngineer) {
                              // prompt for short explanation
                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: Text('Why is this $bin?'),
                                  content: TextField(decoration: InputDecoration(hintText: 'Short explanation')),
                                  actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('OK'))],
                                ),
                              );
                            }
                          },
                          builder: (context, candidate, rejected) => Card(
                            color: placed.containsValue(bin) ? Colors.green[50] : null,
                            child: Center(child: Text(bin, style: TextStyle(fontWeight: FontWeight.bold))),
                          ),
                        );
                      }).toList(),
                    ),
                  )
                ],
              ),
            ),
            ElevatedButton(onPressed: _finish, child: Text('Finish'))
          ],
        ),
      ),
    );
  }
}
