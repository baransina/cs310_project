import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _priorityFilterKey = 'home_priority_filter';

  Future<String> getPriorityFilter() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_priorityFilterKey) ?? 'All';
  }

  Future<void> setPriorityFilter(String priority) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_priorityFilterKey, priority);
  }
}