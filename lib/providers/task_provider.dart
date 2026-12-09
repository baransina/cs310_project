import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../services/task_filter_service.dart';
import '../services/task_service.dart';
import '../utils/task_constants.dart';

class TaskProvider extends ChangeNotifier {
  TaskProvider({
    required TaskService service,
    required TaskFilterService preferences,
    required Stream<String?> userIdChanges,
  })  : _service = service,
        _preferences = preferences {
    _authSub = userIdChanges.listen(_onUserChanged);
    _loadSavedFilter();
  }

  final TaskService _service;
  final TaskFilterService _preferences;
  StreamSubscription<String?>? _authSub;
  StreamSubscription<List<Task>>? _tasksSub;

  String? _uid;
  bool _authKnown = false;
  bool _disposed = false;

  List<Task> _tasks = [];
  bool _isLoading = true;
  String? _error;
  String _filter = 'All';

  List<Task> get tasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get filter => _filter;
  bool get isSignedIn => _uid != null;

  List<Task> get _filtered => _filter == 'All'
      ? _tasks
      : _tasks.where((t) => t.courseCode == _filter).toList();

  List<Task> get activeTasks => _filtered.where((t) => !t.isCompleted).toList()
    ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

  List<Task> get completedTasks =>
      _filtered.where((t) => t.isCompleted).toList();

  Task? taskById(String id) {
    for (final t in _tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  void _onUserChanged(String? uid) {
    if (_authKnown && uid == _uid) return;
    _authKnown = true;
    _uid = uid;
    _listenToTasks();
  }

  void _listenToTasks() {
    _tasksSub?.cancel();
    _tasksSub = null;
    _tasks = [];
    _error = null;

    final uid = _uid;
    if (uid == null) {
      _isLoading = false;
      _notify();
      return;
    }

    _isLoading = true;
    _notify();

    _tasksSub = _service.watchTasks(uid).listen(
      (tasks) {
        _tasks = tasks;
        _isLoading = false;
        _error = null;
        _notify();
      },
      onError: (Object e) {
        debugPrint('Task stream error: $e');
        _isLoading = false;
        _error = 'Could not load your tasks. '
            'Check your connection and try again.';
        _notify();
      },
    );
  }

  void retry() => _listenToTasks();

  String get _requireUid {
    final uid = _uid;
    if (uid == null) throw StateError('No signed-in user');
    return uid;
  }

  Future<void> addTask(Task task) async =>
      _service.addTask(_requireUid, task);

  Future<void> updateTask(Task task) async =>
      _service.updateTask(_requireUid, task);

  Future<void> deleteTask(Task task) async =>
      _service.deleteTask(_requireUid, task.id);

  Future<void> restoreTask(Task task) async =>
      _service.restoreTask(_requireUid, task);

  Future<void> _loadSavedFilter() async {
    try {
      final saved = await _preferences.getTaskFilter();
      if (saved != null && (saved == 'All' || taskCourses.contains(saved))) {
        _filter = saved;
        _notify();
      }
    } catch (e) {
      debugPrint('Could not read saved filter: $e');
    }
  }

  Future<void> setFilter(String value) async {
    if (value == _filter) return;
    _filter = value;
    _notify();
    try {
      await _preferences.setTaskFilter(value);
    } catch (e) {
      debugPrint('Could not save filter: $e');
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _authSub?.cancel();
    _tasksSub?.cancel();
    super.dispose();
  }
}
