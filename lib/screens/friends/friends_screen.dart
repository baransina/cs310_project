import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/event_model.dart';
import '../../models/friend.dart';
import '../../providers/event_provider.dart';
import '../../providers/friend_provider.dart';
import '../../theme.dart';
import '../../utils/event_helpers.dart';
import '../../widgets/common_widgets.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  String query = '';
  final Set<String> _hidden = {};

  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<FriendProvider>();
      if (provider.isSignedIn && provider.myCourses.isEmpty) {
        provider.refreshSuggestions();
      }
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  List<Friend> _visibleFriends(List<Friend> friends) {
    final q = query.trim().toLowerCase();
    return friends
        .where((f) => !_hidden.contains(f.uid))
        .where((f) =>
            q.isEmpty ||
            f.displayName.toLowerCase().contains(q) ||
            f.email.toLowerCase().contains(q))
        .toList();
  }

  Future<void> _follow(Friend f) async {
    final error = await context.read<FriendProvider>().follow(f);
    if (!mounted) return;
    _showMessage(error ?? 'You are now following ${f.displayName}');
  }

  Future<bool> _confirmUnfollow(Friend f) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Unfollow ${f.displayName}?'),
        content: const Text('They will be removed from your friends list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            child: const Text('Unfollow'),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _unfollow(Friend f) async {
    setState(() => _hidden.add(f.uid));
    final error = await context.read<FriendProvider>().unfollow(f);
    if (!mounted) return;
    if (error != null) setState(() => _hidden.remove(f.uid));
    _showMessage(error ?? '${f.displayName} removed');
  }

  String? _validateEmail(String? value) {
    final v = (value ?? '').trim().toLowerCase();
    if (v.isEmpty) return 'Enter a university email';
    final parts = v.split('@');
    if (parts.length != 2 || parts[0].isEmpty || parts[1] != 'sabanciuniv.edu') {
      return 'Use an @sabanciuniv.edu email';
    }
    return null;
  }

  Future<void> _openAddFriend() async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final email = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add friend'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'University email',
              hintText: 'name.surname@sabanciuniv.edu',
            ),
            validator: _validateEmail,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, controller.text.trim().toLowerCase());
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (email == null || !mounted) return;
    _showMessage('Looking for $email…');
    final error = await context.read<FriendProvider>().addByEmail(email);
    if (!mounted) return;
    _showMessage(error ?? 'Friend added');
  }

  void _openSuggestions(String course) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Consumer<FriendProvider>(
        builder: (ctx, provider, _) {
          final list = provider.suggestionsFor(course);
          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page, 0, AppSpacing.page, AppSpacing.lg),
              children: [
                Text('$course classmates', style: AppText.section),
                const SizedBox(height: AppSpacing.sm),
                if (list.isEmpty)
                  const Text('You follow everyone in this course.',
                      style: AppText.small),
                for (final s in list)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: PersonAvatar(name: s.displayName),
                    title: Text(s.displayName, style: AppText.cardTitle),
                    subtitle: Text(
                      s.major.isNotEmpty ? s.major : s.courses.join(' · '),
                      style: AppText.small,
                    ),
                    trailing: FilledButton.tonal(
                      onPressed: () => _follow(s),
                      child: const Text('Follow'),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _friendList(FriendProvider provider, List<EventModel> events) {
    if (provider.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (provider.error != null) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Text(provider.error!,
                textAlign: TextAlign.center, style: AppText.small),
            TextButton(onPressed: provider.retry, child: const Text('Try again')),
          ],
        ),
      );
    }
    if (provider.friends.where((f) => !_hidden.contains(f.uid)).isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Text(
          'No friends yet. Add a classmate by email or follow someone from your courses.',
          textAlign: TextAlign.center,
          style: AppText.small,
        ),
      );
    }

    final visible = _visibleFriends(provider.friends);
    if (visible.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text('No friends match "$query"',
            textAlign: TextAlign.center, style: AppText.small),
      );
    }

    final current = <String, EventModel?>{
      for (final f in visible) f.uid: provider.currentSessionOf(f.uid, events),
    };
    visible.sort((a, b) {
      final aNow = current[a.uid] != null ? 0 : 1;
      final bNow = current[b.uid] != null ? 0 : 1;
      return aNow.compareTo(bNow);
    });

    return Column(
      children: [
        for (final f in visible)
          Dismissible(
            key: ValueKey(f.uid),
            direction: DismissDirection.endToStart,
            confirmDismiss: (_) => _confirmUnfollow(f),
            onDismissed: (_) => _unfollow(f),
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: AppSpacing.lg),
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.red,
                borderRadius: BorderRadius.circular(AppSpacing.radius),
              ),
              child: const Icon(Icons.person_remove, color: Colors.white),
            ),
            child: FriendTile(
              friend: f,
              currentSession: current[f.uid],
              nextSession: provider.nextSessionOf(f.uid, events),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FriendProvider>();
    _hidden.removeWhere((uid) => !provider.isFollowing(uid));
    final events = context.watch<EventProvider>().events;
    final studyingNow = provider.friendsStudyingNow(events);
    final courseCounts = provider.suggestionCounts;

    if (!provider.isSignedIn) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Text('Sign in to see your friends', style: AppText.small),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Friends', style: AppText.title),
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: provider.refreshSuggestions,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(AppSpacing.page,
                    AppSpacing.sm, AppSpacing.page, AppSpacing.md),
                children: [
                  TextField(
                    onChanged: (v) => setState(() => query = v),
                    decoration: appInputDecoration(
                      hint: 'Search friends',
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (studyingNow > 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Row(
                        children: [
                          const Icon(Icons.circle,
                              size: 10, color: AppColors.green),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            '$studyingNow ${studyingNow == 1 ? 'friend' : 'friends'} studying now',
                            style: AppText.label,
                          ),
                        ],
                      ),
                    ),
                  _friendList(provider, events),
                  if (courseCounts.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    const Text('Same courses', style: AppText.section),
                    const SizedBox(height: AppSpacing.sm),
                    for (final entry in courseCounts.entries)
                      Card(
                        elevation: 0,
                        color: AppColors.card,
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        shape: appCardShape(),
                        child: ListTile(
                          onTap: () => _openSuggestions(entry.key),
                          leading: const Icon(Icons.group_add_outlined,
                              color: AppColors.primary),
                          title: Text(
                            '${entry.key} · ${entry.value} '
                            '${entry.value == 1 ? 'classmate' : 'classmates'} '
                            "you don't follow yet",
                            style: AppText.body,
                          ),
                          trailing: const Icon(Icons.chevron_right),
                        ),
                      ),
                  ] else if (provider.classmatesLoading) ...[
                    const SizedBox(height: AppSpacing.md),
                    const Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.md),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: _openAddFriend,
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text('Add friend'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radius),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FriendTile extends StatelessWidget {
  const FriendTile({
    super.key,
    required this.friend,
    this.currentSession,
    this.nextSession,
  });

  final Friend friend;
  final EventModel? currentSession;
  final EventModel? nextSession;

  @override
  Widget build(BuildContext context) {
    final now = currentSession;
    final next = nextSession;

    String subtitle;
    Widget? tag;
    if (now != null) {
      subtitle = 'Studying · ${now.courseCode} at ${now.location}';
      tag = const StatusTag(text: 'Studying', color: AppColors.green);
    } else if (next != null) {
      subtitle =
          'Next: ${next.courseCode} · ${formatDay(next.dateTime)} ${formatTime(next.dateTime)}';
      tag = const StatusTag(text: 'Going', color: AppColors.primary);
    } else if (friend.major.isNotEmpty) {
      subtitle = friend.major;
    } else {
      subtitle = friend.courses.isEmpty ? friend.email : friend.courses.join(' · ');
    }

    return Card(
      elevation: 0,
      color: AppColors.card,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: appCardShape(),
      child: ListTile(
        leading: PersonAvatar(name: friend.displayName),
        title: Text(friend.displayName, style: AppText.cardTitle),
        subtitle: Text(subtitle, style: AppText.small),
        trailing: tag,
      ),
    );
  }
}
