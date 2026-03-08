import 'package:famflow/features/children/domain/child.dart';
import 'package:famflow/features/logistics/data/logistics_controller.dart';
import 'package:famflow/ui/components/empty_state_card.dart';
import 'package:famflow/ui/components/event_card.dart';
import 'package:famflow/ui/components/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ChildDetailPage extends ConsumerWidget {
  const ChildDetailPage({super.key, required this.childId});

  final String childId;

  static final _time = DateFormat('EEE • h:mm a');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final state = ref.watch(logisticsControllerProvider);
    final controller = ref.read(logisticsControllerProvider.notifier);

    final Child? child = state.children.where((c) => c.id == childId).firstOrNull;
    if (child == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Child', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: EmptyStateCard(
              icon: Icons.error_outline,
              title: 'Child not found',
              body: 'This profile may have been removed or is in a different family.',
              primaryAction: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back'),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final now = DateTime.now();
    final all = controller.eventsForChild(childId);
    final upcoming = all.where((e) => !e.endsAt.isBefore(now)).toList();
    final past = all.where((e) => e.endsAt.isBefore(now)).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(child.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SectionHeader(title: 'Upcoming Events'),
            const SizedBox(height: 10),
            if (upcoming.isEmpty)
              const EmptyStateCard(
                icon: Icons.event_available_outlined,
                title: 'No upcoming events',
                body: 'Events you add for this child will appear here.',
              )
            else
              ...upcoming.map((e) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: EventCard(
                      childName: child.name,
                      childColor: Color(child.colorValue),
                      title: e.title,
                      timeLabel: '${_time.format(e.startsAt)} – ${_time.format(e.endsAt)}',
                      location: e.location,
                      responsibleLabel: e.responsibleLabel,
                    ),
                  ),
                );
              }),

            const SizedBox(height: 8),
            const SectionHeader(title: 'Past Events'),
            const SizedBox(height: 10),
            if (past.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('No past events yet.', style: TextStyle(color: scheme.onSurfaceVariant)),
                ),
              )
            else
              ...past.take(12).map((e) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: EventCard(
                      childName: child.name,
                      childColor: Color(child.colorValue),
                      title: e.title,
                      timeLabel: '${_time.format(e.startsAt)} – ${_time.format(e.endsAt)}',
                      location: e.location,
                      responsibleLabel: e.responsibleLabel,
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

