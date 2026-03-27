import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  PreferencesService(this._prefs);

  static const _keySavedDirectory = 'savedDirectory';
  static const _keyServerPort = 'serverPort';
  static const int defaultPort = 8080;

  final SharedPreferences _prefs;

  static Future<PreferencesService> create() async {
    var prefs = await SharedPreferences.getInstance();
    return PreferencesService(prefs);
  }

  String? get savedDirectory => _prefs.getString(_keySavedDirectory);

  Future<void> setSavedDirectory(String path) =>
      _prefs.setString(_keySavedDirectory, path);

  int get serverPort => _prefs.getInt(_keyServerPort) ?? defaultPort;

  Future<void> setServerPort(int port) => _prefs.setInt(_keyServerPort, port);
}
