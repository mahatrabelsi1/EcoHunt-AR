class StorageService {
  static String? _savedLevel;

  static Future<void> init() async {}

  static String? getSavedLevel() {
    return _savedLevel;
  }

  static Future<void> saveLevel(String levelKey) async {
    _savedLevel = levelKey;
  }
}
