import 'dart:async';
import 'package:flutter/material.dart';
import '../models/deadline_model.dart';
import '../services/deadline_service.dart';

class DeadlineProvider extends ChangeNotifier {
  final DeadlineService _service = DeadlineService();
  StreamSubscription<List<DeadlineModel>>? _subscription;

  List<DeadlineModel> _deadlines = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<DeadlineModel> get deadlines => _deadlines;
  DeadlineModel? get nextDeadline =>
      _deadlines.isNotEmpty ? _deadlines.first : null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  DeadlineProvider() {
    listenToDeadlines();
  }

  void listenToDeadlines() {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _subscription?.cancel();
    _subscription = _service.streamDeadlines().listen(
          (data) {
        _deadlines = data;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        _errorMessage = 'Deadlines yüklenemedi: $error';
        notifyListeners();
      },
    );
  }

  Future<bool> addDeadline({
    required String title,
    required String courseCode,
    required DateTime dueDate,
    int progress = 0,
  }) async {
    try {
      await _service.addDeadline(
        title: title,
        courseCode: courseCode,
        dueDate: dueDate,
        progress: progress,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Ekleme hatası: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProgress(String id, int newProgress) async {
    try {
      await _service.updateProgress(id, newProgress);
      return true;
    } catch (e) {
      _errorMessage = 'Güncelleme hatası: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteDeadline(String id) async {
    try {
      await _service.deleteDeadline(id);
      return true;
    } catch (e) {
      _errorMessage = 'Silme hatası: $e';
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}