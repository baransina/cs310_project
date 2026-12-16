import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/event_model.dart';
import '../../providers/event_provider.dart';
import '../../theme.dart';
import '../../utils/event_helpers.dart';
import '../../widgets/common_widgets.dart';
import 'create_event_screen.dart';
import 'event_detail_screen.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  bool showMap = false;
  final Set<String> _busy = {};

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _join(EventModel e) async {
    setState(() => _busy.add(e.id));
    final error = await context.read<EventProvider>().join(e);
    if (!mounted) return;
    setState(() => _busy.remove(e.id));
    _showMessage(error ?? 'You joined ${e.title}');
  }

  Future<void> _openDetail(EventModel e) async {
    final cancelled = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: e.id)),
    );
    if (!mounted) return;
    if (cancelled == true) _showMessage('Session cancelled: ${e.title}');
  }

  Future<void> _hostSession() async {
    final provider = context.read<EventProvider>();
    if (provider.myCourses.isEmpty) await provider.loadProfile();
    if (!mounted) return;
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CreateEventScreen()),
    );
    if (!mounted) return;
    if (created == true) _showMessage('Session created');
  }

  Widget _buildList(EventProvider provider) {
    if (!provider.isSignedIn) {
      return const _CenteredMessage(
        icon: Icons.lock_outline,
        title: 'Sign in to see study sessions',
      );
    }
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null) {
      return _CenteredMessage(
        icon: Icons.cloud_off,
        title: provider.error!,
        action: TextButton(
          onPressed: provider.retry,
          child: const Text('Try again'),
        ),
      );
    }
    final events = provider.events;
    if (events.isEmpty) {
      return const _CenteredMessage(
        icon: Icons.event_available_outlined,
        title: 'No sessions yet. Host the first one!',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      itemCount: events.length,
      itemBuilder: (context, i) {
        final e = events[i];
        return EventCard(
          key: ValueKey(e.id),
          event: e,
          isHost: provider.isHost(e),
          isJoined: provider.isJoined(e),
          isBusy: _busy.contains(e.id),
          onTap: () => _openDetail(e),
          onJoin: () => _join(e),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EventProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Study events', style: AppText.title),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.md),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                      value: false,
                      label: Text('List'),
                      icon: Icon(Icons.view_list)),
                  ButtonSegment(
                      value: true, label: Text('Map'), icon: Icon(Icons.map)),
                ],
                selected: {showMap},
                onSelectionChanged: (s) => setState(() => showMap = s.first),
              ),
            ),
          ),
          Expanded(
            child: showMap ? const _MapPlaceholder() : _buildList(provider),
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
                  onPressed: provider.isSignedIn ? _hostSession : null,
                  icon: const Icon(Icons.add),
                  label: const Text('Host a session'),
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

class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.isHost,
    required this.isJoined,
    required this.isBusy,
    required this.onTap,
    required this.onJoin,
  });

  final EventModel event;
  final bool isHost;
  final bool isJoined;
  final bool isBusy;
  final VoidCallback onTap;
  final VoidCallback onJoin;

  Widget _actionButton() {
    if (isHost) {
      return const StatusTag(text: 'Hosting', color: AppColors.primary);
    }
    if (isJoined) {
      return const StatusTag(text: 'Going', color: AppColors.green);
    }
    if (event.isFull) {
      return const FilledButton(onPressed: null, child: Text('Full'));
    }
    if (isBusy) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    return FilledButton(
      onPressed: onJoin,
      style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
      child: const Text('Join'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final e = event;
    return Card(
      elevation: 0,
      color: AppColors.card,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: appCardShape(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CourseChip(course: e.courseCode),
                    const SizedBox(height: AppSpacing.sm),
                    Text(e.title, style: AppText.cardTitle),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${e.location} · ${formatDay(e.dateTime)} ${formatTime(e.dateTime)}',
                      style: AppText.small,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Icon(Icons.people_outline,
                            size: 16,
                            color: e.isFull ? AppColors.red : AppColors.textGrey),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          '${e.seatsTaken}/${e.maxParticipants} seats',
                          style: AppText.small.copyWith(
                              color: e.isFull ? AppColors.red : null),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _actionButton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.icon, required this.title, this.action});

  final IconData icon;
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.textGrey),
            const SizedBox(height: AppSpacing.sm),
            Text(title, textAlign: TextAlign.center, style: AppText.small),
            if (action != null) action!,
          ],
        ),
      ),
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.map_outlined, size: 64, color: AppColors.textGrey),
          SizedBox(height: AppSpacing.sm),
          Text('Campus map is coming soon', style: AppText.section),
          SizedBox(height: AppSpacing.xs),
          Text('Use the list view for now.', style: AppText.small),
        ],
      ),
    );
  }
}
