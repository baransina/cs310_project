import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/event_model.dart';
import '../../providers/event_provider.dart';
import '../../theme.dart';
import '../../utils/event_helpers.dart';
import '../../widgets/common_widgets.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({super.key, required this.eventId});
  final String eventId;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  bool _busy = false;
  bool _cancelling = false;

  EventProvider get _provider => context.read<EventProvider>();

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _runAction(
    Future<String?> Function() action,
    String successText,
  ) async {
    setState(() => _busy = true);
    final error = await action();
    if (!mounted) return;
    setState(() => _busy = false);
    _showMessage(error ?? successText);
  }

  Future<void> _join(EventModel e) => _runAction(
        () => _provider.join(e),
        "You're in! See you there.",
      );

  Future<void> _leave(EventModel e) => _runAction(
        () => _provider.leave(e),
        'You left ${e.title}',
      );

  Future<void> _cancelSession(EventModel e) async {
    final others = e.seatsTaken - 1;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel this session?'),
        content: Text(others > 0
            ? '$others ${others == 1 ? 'person has' : 'people have'} joined. '
                'The session will be removed for everyone.'
            : 'The session will be removed from the list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            child: const Text('Cancel session'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _busy = true;
      _cancelling = true;
    });
    final error = await _provider.cancel(e);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _busy = false;
      _cancelling = false;
    });
    _showMessage(error);
  }

  Widget _mainButton(EventModel e, EventProvider provider) {
    final shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radius));

    if (_busy) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.isHost(e)) {
      return OutlinedButton(
        onPressed: () => _cancelSession(e),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.red,
          side: const BorderSide(color: AppColors.red),
          shape: shape,
        ),
        child: const Text('Cancel session'),
      );
    }
    if (provider.isJoined(e)) {
      return OutlinedButton(
        onPressed: () => _leave(e),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.red,
          side: const BorderSide(color: AppColors.red),
          shape: shape,
        ),
        child: const Text('Leave session'),
      );
    }
    return FilledButton(
      onPressed: e.isFull ? null : () => _join(e),
      style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary, shape: shape),
      child: Text(e.isFull ? 'Session is full' : 'Join session'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EventProvider>();
    final e = provider.eventById(widget.eventId);

    if (e == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          title: const Text('Events', style: AppText.section),
        ),
        body: Center(
          child: _cancelling
              ? const CircularProgressIndicator()
              : const Text('This session is no longer available',
                  style: AppText.small),
        ),
      );
    }

    final isHost = provider.isHost(e);
    final visibilityText = e.visibility == EventVisibility.friends
        ? 'Visible to friends'
        : 'Open to everyone in ${e.courseCode}';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Events', style: AppText.section),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.lg),
        children: [
          Text(
            e.location.toUpperCase(),
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(e.title, style: AppText.title),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${formatDay(e.dateTime)} · ${formatTime(e.dateTime)} – ${formatTime(e.endTime)}',
            style: AppText.body,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(isHost ? 'Hosted by you' : 'Hosted by ${e.hostName}',
              style: AppText.small),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              CourseChip(course: e.courseCode),
              const SizedBox(width: AppSpacing.sm),
              Flexible(child: Text(visibilityText, style: AppText.small)),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              const Text('Participants', style: AppText.section),
              const Spacer(),
              Text('${e.seatsTaken} of ${e.maxParticipants} seats',
                  style: AppText.small.copyWith(
                      color: e.isFull ? AppColors.red : null)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.xs),
            child: LinearProgressIndicator(
              value: (e.seatsTaken / e.maxParticipants).clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: AppColors.border,
              color: e.isFull ? AppColors.red : AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              for (final id in e.attendeeIds)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PersonAvatar(name: e.nameOf(id)),
                    const SizedBox(height: AppSpacing.xs),
                    Text(id == provider.uid ? 'You' : e.nameOf(id),
                        style: AppText.small),
                  ],
                ),
            ],
          ),

          if (e.note.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(AppSpacing.radius),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(e.note, style: AppText.body),
            ),
          ],

          const SizedBox(height: AppSpacing.lg),
          SizedBox(height: 50, child: _mainButton(e, provider)),
          const SizedBox(height: AppSpacing.sm),
          TextButton.icon(
            onPressed: () =>
                _showMessage('Group chat is an optional feature, coming soon'),
            icon: const Icon(Icons.chat_bubble_outline),
            label: const Text('Open group chat'),
          ),
        ],
      ),
    );
  }
}
