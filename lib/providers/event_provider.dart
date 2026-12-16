import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../models/event_model.dart';
import '../services/event_service.dart';
import '../services/user_service.dart';

class EventProvider extends ChangeNotifier {
  EventProvider({
    required EventService service,
    required Stream<User?> authChanges,
    UserService? userService,
  })  : _service = service,
        _userService = userService ?? UserService() {
    _authSub = authChanges.listen(_onUserChanged);
  }

  final EventService _service;
  final UserService _userService;
  String? _profileName;
  List<String> _profileCourses = [];
  StreamSubscription<User?>? _authSub;
  StreamSubscription<List<EventModel>>? _eventsSub;

  User? _user;
  bool _authKnown = false;
  bool _disposed = false;

  List<EventModel> _events = [];
  bool _isLoading = true;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isSignedIn => _user != null;
  String? get uid => _user?.uid;

  String get userName {
    final user = _user;
    if (user == null) return 'Student';
    final profile = _profileName?.trim();
    if (profile != null && profile.isNotEmpty) return profile;
    final display = user.displayName?.trim();
    if (display != null && display.isNotEmpty) return display;
    final email = user.email;
    if (email != null && email.contains('@')) return email.split('@').first;
    return 'Student';
  }

  List<String> get myCourses => _profileCourses;

  List<EventModel> get events =>
      _events.where((e) => !e.hasEnded).toList(growable: false);

  EventModel? eventById(String id) {
    for (final e in _events) {
      if (e.id == id) return e;
    }
    return null;
  }

  bool isJoined(EventModel e) => e.isJoinedBy(uid);
  bool isHost(EventModel e) => e.isHostedBy(uid);

  EventModel? get nextJoinedEvent {
    for (final e in events) {
      if (isJoined(e)) return e;
    }
    return null;
  }

  void _onUserChanged(User? user) {
    if (_authKnown && user?.uid == _user?.uid) {
      _user = user;
      return;
    }
    _authKnown = true;
    _user = user;
    _profileName = null;
    _profileCourses = [];
    _listenToEvents();
    if (user != null) loadProfile();
  }

  Future<void> loadProfile() async {
    final uid = _user?.uid;
    if (uid == null) return;
    try {
      final profile = await _userService.getUser(uid);
      if (uid != _user?.uid || profile == null) return;
      _profileName = profile.name;
      _profileCourses = profile.courses;
      _notify();
    } catch (e) {
      debugPrint('Profile load error: $e');
    }
  }

  void _listenToEvents() {
    _eventsSub?.cancel();
    _eventsSub = null;
    _events = [];
    _error = null;

    if (_user == null) {
      _isLoading = false;
      _notify();
      return;
    }

    _isLoading = true;
    _notify();

    _eventsSub = _service.watchUpcomingEvents().listen(
      (events) {
        _events = events;
        _isLoading = false;
        _error = null;
        _notify();
      },
      onError: (Object e) {
        debugPrint('Event stream error: $e');
        _isLoading = false;
        _error = 'Could not load study sessions. '
            'Check your connection and try again.';
        _notify();
      },
    );
  }

  void retry() => _listenToEvents();

  Future<String?> createEvent({
    required String title,
    required String courseCode,
    required String location,
    required DateTime dateTime,
    required int durationMinutes,
    required int maxParticipants,
    required EventVisibility visibility,
    required String note,
  }) async {
    final me = uid;
    if (me == null) return 'Please sign in first';
    final event = EventModel(
      id: '',
      hostId: me,
      hostName: userName,
      title: title,
      courseCode: courseCode,
      location: location,
      dateTime: dateTime,
      durationMinutes: durationMinutes,
      maxParticipants: maxParticipants,
      visibility: visibility,
      note: note,
      attendeeIds: [me],
      attendeeNames: {me: userName},
    );
    return _run(() => _service.createEvent(event));
  }

  Future<String?> join(EventModel e) {
    final me = uid;
    if (me == null) return Future.value('Please sign in first');
    return _run(
        () => _service.joinEvent(eventId: e.id, uid: me, name: userName));
  }

  Future<String?> leave(EventModel e) {
    final me = uid;
    if (me == null) return Future.value('Please sign in first');
    if (isHost(e)) return Future.value('Hosts cannot leave their session');
    return _run(() => _service.leaveEvent(eventId: e.id, uid: me));
  }

  Future<String?> cancel(EventModel e) {
    if (!isHost(e)) return Future.value('Only the host can cancel');
    return _run(() => _service.deleteEvent(e.id));
  }

  Future<String?> _run(Future<Object?> Function() action) async {
    try {
      await action();
      return null;
    } on EventException catch (e) {
      return e.message;
    } on FirebaseException catch (e) {
      debugPrint('Event action failed: ${e.code} ${e.message}');
      if (e.code == 'permission-denied') {
        return 'You are not allowed to do this';
      }
      return 'Something went wrong. Try again.';
    } catch (e) {
      debugPrint('Event action failed: $e');
      return 'Something went wrong. Try again.';
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _authSub?.cancel();
    _eventsSub?.cancel();
    super.dispose();
  }
}
