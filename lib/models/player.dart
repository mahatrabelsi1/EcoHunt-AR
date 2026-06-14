// Simple player model storing selected level
class Player {
  final String levelKey; // 'cadet' or 'engineer'
  Player(this.levelKey);
  String get displayName => levelKey == 'engineer' ? 'Eco Engineer' : 'Green Cadet';
}
