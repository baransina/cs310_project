import 'package:flutter/material.dart';
import '../services/preferences_service.dart';

class SettingsProvider extends ChangeNotifier {
  final PreferencesService _prefsService = PreferencesService();
  String _selectedPriority = 'All';

  String get selectedPriority => _selectedPriority;

  SettingsProvider() {
    loadSettings();
  }

  Future<void> loadSettings() async {
    _selectedPriority = await _prefsService.getPriorityFilter();
    notifyListeners();
  }

  Future<void> setPriority(String priority) async {
    if (_selectedPriority == priority) return;
    _selectedPriority = priority;
    notifyListeners();
    await _prefsService.setPriorityFilter(priority);
  }
}