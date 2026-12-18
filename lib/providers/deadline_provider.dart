import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/deadline_model.dart';
import '../services/deadline_service.dart';

class DeadlineProvider extends ChangeNotifier {
  final DeadlineService _service = DeadlineService();
  StreamSubscription<List<DeadlineModel>>? _subscription;
  StreamSubscription<User?>? _authSubscription;
  String? _uid;
  bool _authKnown = false;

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
    // Giriş yapan kullanıcı değişince o kullanıcının deadline'larını dinle
    _authSubscription =
        FirebaseAuth.instance.authStateChanges().listen(_onUserChanged);
  }

  void _onUserChanged(User? user) {
    if (_authKnown && user?.uid == _uid) return;
    _authKnown = true;
    _uid = user?.uid;
    listenToDeadlines();
  }

  void listenToDeadlines() {
    _subscription?.cancel();
    _subscription = null;
    _deadlines = [];
    _errorMessage = null;

    final uid = _uid;
    if (uid == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    _subscription = _service.streamDeadlines(uid).listen(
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
    final uid = _uid;
    if (uid == null) return false;
    try {
      await _service.addDeadline(
        uid: uid,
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
    final uid = _uid;
    if (uid == null) return false;
    try {
      final clamped = newProgress.clamp(0, 100);
      debugPrint('UPDATE PROGRESS ÇAĞRILDI -> id: "$id", yeni değer: $clamped');
      await _service.updateProgress(uid, id, clamped);
      return true;
    } catch (e) {
      debugPrint('UPDATE PROGRESS HATASI: $e');
      _errorMessage = 'Güncelleme hatası: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteDeadline(String id) async {
    final uid = _uid;
    if (uid == null) return false;
    try {
      await _service.deleteDeadline(uid, id);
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
    _authSubscription?.cancel();
    _subscription?.cancel();
    super.dispose();
  }
}