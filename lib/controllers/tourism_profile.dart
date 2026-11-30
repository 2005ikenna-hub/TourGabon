import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TourismProfile extends ChangeNotifier {
  String _type = 'Local';
  String _language = 'fr';

  String get type => _type;
  String get language => _language;
  bool get isLocal => _type == 'Local';

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    _type = preferences.getString('tourgabon_profile_type') ?? 'Local';
    _language = preferences.getString('tourgabon_profile_language') ?? 'fr';
    notifyListeners();
  }

  Future<void> update({required String type, required String language}) async {
    _type = type == 'Étranger' ? 'Étranger' : 'Local';
    _language = language == 'en' ? 'en' : 'fr';
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('tourgabon_profile_type', _type);
    await preferences.setString('tourgabon_profile_language', _language);
    notifyListeners();
  }
}
