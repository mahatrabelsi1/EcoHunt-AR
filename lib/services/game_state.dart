import '../models/player.dart';
import '../models/score.dart';
import 'storage_service.dart';

// Simple singleton to hold current game state and scores.
class GameState {
  GameState._private();
  static final GameState instance = GameState._private();

  Player? player;
  Score scores = Score();
  final List<int> levelScores = List.filled(5, 0);
  final List<bool> realWorldMissions = List.filled(5, false);

  void setLevel(String levelKey) {
    player = Player(levelKey);
    StorageService.saveLevel(levelKey);
  }

  void resetScores() {
    scores = Score();
    for (var i = 0; i < levelScores.length; i++) {
      levelScores[i] = 0;
      realWorldMissions[i] = false;
    }
  }

  bool isLevelUnlocked(int levelId) {
    if (levelId <= 1) return true;
    return levelScores[levelId - 2] > 0;
  }

  bool isRealWorldMissionValidated(int levelId) {
    if (levelId < 1 || levelId > realWorldMissions.length) return false;
    return realWorldMissions[levelId - 1];
  }

  void validateRealWorldMission(int levelId, {bool validated = true}) {
    if (levelId < 1 || levelId > realWorldMissions.length) return;
    realWorldMissions[levelId - 1] = validated;
  }

  void completeLevel(int levelId, int score) {
    if (levelId < 1 || levelId > levelScores.length) return;
    levelScores[levelId - 1] = score;
    scores.recycling = levelScores[0];
    scores.climate = ((levelScores[1] + levelScores[2]) / 2).round();
    scores.magnetism = ((levelScores[3] + levelScores[4]) / 2).round();
  }

  int completedLevels() {
    return levelScores.where((score) => score > 0).length;
  }

  int totalPercent() {
    final completed = levelScores.where((score) => score > 0).toList();
    if (completed.isEmpty) return 0;
    return (completed.reduce((a, b) => a + b) / completed.length).round();
  }

  String healthMessage() {
    final t = totalPercent();
    if (t <= 40) return 'Planet in danger';
    if (t <= 70) return 'Planet recovering';
    return 'Planet saved';
  }
}
