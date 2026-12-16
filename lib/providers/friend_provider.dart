import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../models/event_model.dart';
import '../models/friend.dart';
import '../services/friend_service.dart';
import '../services/user_service.dart';

class FriendProvider extends ChangeNotifier {
  FriendProvider({
    required FriendService service,
    required Stream<User?> authChanges,
    UserService? userService,
  })  : _service = service,
        _userService = userService ?? UserService() {
    _authSub = authChanges.listen(_onUserChanged);
  }

  final FriendService _service;
  final UserService _userService;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<List<Friend>>? _friendsSub;
  bool _disposed = false;

  String? _uid;
  List<String> _myCourses = [];
  List<Friend> _friends = [];
  List<Friend> _classmates = [];
  bool _isLoading = true;
  bool _classmatesLoading = false;
  String? _error;

  bool get isSignedIn => _uid != null;
  bool get isLoading => _isLoading;
  bool get classmatesLoading => _classmatesLoading;
  String? get error => _error;
  List<String> get myCourses => _myCourses;
  List<Friend> get friends => _friends;

  bool isFollowing(String uid) => _friends.any((f) => f.uid == uid);

  List<Friend> get suggestions => _classmates
      .where((c) => c.uid != _uid && !isFollowing(c.uid))
      .toList(growable: false);

  Map<String, int> get suggestionCounts {
    final counts = <String, int>{};
    for (final course in _myCourses) {
      final n = suggestions.where((s) => s.courses.contains(course)).length;
      if (n > 0) counts[course] = n;
    }
    return counts;
  }

  List<Friend> suggestionsFor(String course) =>
      suggestions.where((s) => s.courses.contains(course)).toList();

  EventModel? currentSessionOf(String uid, List<EventModel> events) {
    final now = DateTime.now();
    for (final e in events) {
      if (e.attendeeIds.contains(uid) &&
          !e.dateTime.isAfter(now) &&
          e.endTime.isAfter(now)) {
        return e;
      }
    }
    return null;
  }

  EventModel? nextSessionOf(String uid, List<EventModel> events) {
    final now = DateTime.now();
    for (final e in events) {
      if (e.attendeeIds.contains(uid) && e.dateTime.isAfter(now)) return e;
    }
    return null;
  }

  int friendsStudyingNow(List<EventModel> events) =>
      _friends.where((f) => currentSessionOf(f.uid, events) != null).length;

  void _onUserChanged(User? user) {
    if (user?.uid == _uid && (user != null || !_isLoading)) return;
    _uid = user?.uid;
    _friendsSub?.cancel();
    _friendsSub = null;
    _friends = [];
    _classmates = [];
    _myCourses = [];
    _error = null;

    if (user == null) {
      _isLoading = false;
      _notify();
      return;
    }

    _isLoading = true;
    _notify();
    _listenToFriends(user.uid);
    _loadClassmates(user.uid);
  }

  void _listenToFriends(String uid) {
    _friendsSub = _service.watchFollowing(uid).listen(
      (friends) {
        if (uid != _uid) return;
        _friends = friends;
        _isLoading = false;
        _error = null;
        _notify();
      },
      onError: (Object e) {
        debugPrint('Friends stream error: $e');
        _isLoading = false;
        _error = 'Could not load your friends. Check your connection.';
        _notify();
      },
    );
  }

  Future<void> _loadClassmates(String uid) async {
    _classmatesLoading = true;
    _notify();
    try {
      final profile = await _userService.getUser(uid);
      if (uid != _uid) return;
      _myCourses = profile?.courses ?? [];
      final classmates = await _service.findClassmates(_myCourses);
      if (uid != _uid) return;
      _classmates = classmates;
    } catch (e) {
      debugPrint('Classmates load error: $e');
    } finally {
      if (uid == _uid) {
        _classmatesLoading = false;
        _notify();
      }
    }
  }

  void retry() {
    final uid = _uid;
    if (uid == null) return;
    _friendsSub?.cancel();
    _error = null;
    _isLoading = true;
    _notify();
    _listenToFriends(uid);
    _loadClassmates(uid);
  }

  Future<void> refreshSuggestions() async {
    final uid = _uid;
    if (uid != null) await _loadClassmates(uid);
  }

  Future<String?> follow(Friend friend) {
    final uid = _uid;
    if (uid == null) return Future.value('Please sign in first');
    if (friend.uid == uid) return Future.value("You can't follow yourself");
    return _run(() => _service.follow(uid, friend));
  }

  Future<String?> unfollow(Friend friend) {
    final uid = _uid;
    if (uid == null) return Future.value('Please sign in first');
    return _run(() => _service.unfollow(uid, friend.uid));
  }

  Future<String?> addByEmail(String email) async {
    final uid = _uid;
    if (uid == null) return 'Please sign in first';
    try {
      final friend = await _service.findByEmail(email);
      if (friend == null) return 'No CampusConnect user with this email';
      if (friend.uid == uid) return "That's your own email";
      if (isFollowing(friend.uid)) {
        return '${friend.displayName} is already your friend';
      }
      await _service.follow(uid, friend);
      return null;
    } on FirebaseException catch (e) {
      debugPrint('Add friend failed: ${e.code} ${e.message}');
      if (e.code == 'permission-denied') {
        return 'You are not allowed to do this';
      }
      return 'Something went wrong. Try again.';
    } catch (e) {
      debugPrint('Add friend failed: $e');
      return 'Something went wrong. Try again.';
    }
  }

  Future<String?> _run(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } on FirebaseException catch (e) {
      debugPrint('Friend action failed: ${e.code} ${e.message}');
      if (e.code == 'permission-denied') {
        return 'You are not allowed to do this';
      }
      return 'Something went wrong. Try again.';
    } catch (e) {
      debugPrint('Friend action failed: $e');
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
    _friendsSub?.cancel();
    super.dispose();
  }
}
