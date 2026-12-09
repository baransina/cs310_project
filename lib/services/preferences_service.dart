import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _taskFilterKey = 'task_course_filter';

  Future<String?> getTaskFilter() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_taskFilterKey);
  }

  Future<void> setTaskFilter(String filter) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_taskFilterKey, filter);
  }
}
