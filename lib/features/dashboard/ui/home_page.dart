import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:famflow/features/logistics/data/logistics_controller.dart';
import 'package:intl/intl.dart';
import 'package:famflow/ui/components/empty_state_card.dart';
import 'package:famflow/ui/components/event_card.dart';
import 'package:famflow/ui/components/section_header.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  static final _time = DateFormat('EEE • h:mm a');

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    ref.watch(logisticsControllerProvider);
    final controller = ref.read(logisticsControllerProvider.notifier);

    final now = DateTime.now();
    final upcoming = controller.upcomingEvents(from: now, window: const Duration(days: 14));
    final my = controller.myResponsibilities(from: now, window: const Duration(days: 7));

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Text(
        //   'Today: ${_today.format(now)}',
        //   style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        // ),
        // const SizedBox(height: 12),

        const SectionHeader(
          title: 'Your Responsibilities',
          subtitle: 'Today / This week',
        ),
        const SizedBox(height: 10),
        if (my.isEmpty)
          const EmptyStateCard(
            icon: Icons.verified_user_outlined,
            title: 'Nothing assigned to you',
            body: 'When you assign responsibility for an event, it will show up here.',
          )
        else
          ...my.take(3).map((e) {
            final child = controller.childById(e.childId);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: EventCard(
                  childName: child?.name ?? 'Child',
                  childColor: Color(child?.colorValue ?? scheme.primary.toARGB32()),
                  title: e.title,
                  timeLabel: _time.format(e.startsAt),
                  location: e.location,
                  responsibleLabel: 'You',
                ),
              ),
            );
          }),

        const SizedBox(height: 8),
        const SectionHeader(
          title: 'Upcoming Family Events',
          subtitle: 'Sorted by date',
        ),
        const SizedBox(height: 10),
        if (upcoming.isEmpty)
          const EmptyStateCard(
            icon: Icons.event_note_outlined,
            title: 'No events yet',
            body: 'Add your first family event to get started.',
          )
        else
          ...upcoming.take(6).map((e) {
            final child = controller.childById(e.childId);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: EventCard(
                  childName: child?.name ?? 'Child',
                  childColor: Color(child?.colorValue ?? scheme.primary.toARGB32()),
                  title: e.title,
                  timeLabel: '${_time.format(e.startsAt)} – ${_time.format(e.endsAt)}',
                  location: e.location,
                  responsibleLabel: e.responsibleLabel,
                ),
              ),
            );
          }),

        // const SizedBox(height: 4),
        // SectionHeader(
        //   title: 'Children',
        //   subtitle: '${state.children.length} in your family',
        // ),
        // const SizedBox(height: 10),
        // Card(
        //   child: Column(
        //     children: [
        //       for (final c in state.children) ...[
        //         ListTile(
        //           leading: AvatarCircle(label: c.name, color: Color(c.colorValue), size: 40),
        //           title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        //           subtitle: Text(
        //             '${controller.eventsForChild(c.id).where((e) => !e.endsAt.isBefore(now)).length} upcoming',
        //             style: TextStyle(color: scheme.onSurfaceVariant),
        //           ),
        //         ),
        //         if (c != state.children.last) const Divider(height: 1),
        //       ],
        //     ],
        //   ),
        // ),
      ],
    );
  }
}