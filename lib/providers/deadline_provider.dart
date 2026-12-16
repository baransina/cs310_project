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

  DeadlineModel? get nextDeadline {
    if (_deadlines.isEmpty) return null;
    final incomplete = _deadlines.where((d) => d.progress < 100);
    return incomplete.isNotEmpty ? incomplete.first : _deadlines.first;
  }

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
        debugPrint('DEADLINE STREAM HATASI: $error');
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
      debugPrint('DEADLINE EKLEME HATASI: $e');
      _errorMessage = 'Ekleme hatası: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProgress(String id, int newProgress) async {
    try {
      final clamped = newProgress.clamp(0, 100);
      debugPrint('UPDATE PROGRESS ÇAĞRILDI -> id: "$id", yeni değer: $clamped');
      await _service.updateProgress(id, clamped);
      return true;
    } catch (e) {
      debugPrint('UPDATE PROGRESS HATASI: $e');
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
      debugPrint('DEADLINE SİLME HATASI: $e');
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