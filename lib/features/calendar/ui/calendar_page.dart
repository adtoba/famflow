import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:famflow/features/logistics/data/logistics_controller.dart';
import 'package:famflow/features/events/domain/family_event.dart';
import 'package:famflow/ui/components/event_card.dart';
import 'package:famflow/ui/components/section_header.dart';
import 'package:intl/intl.dart';

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  late DateTime _selectedDay;
  static final _dow = DateFormat('EEE');
  static final _month = DateFormat('MMMM yyyy');
  static final _time = DateFormat('h:mm a');
  static final _dayLabel = DateFormat('EEE, d MMM');

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDay = DateTime(now.year, now.month, now.day);
  }

  DateTime _startOfWeek(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    // Monday as start-of-week.
    final delta = (d.weekday + 6) % 7;
    return d.subtract(Duration(days: delta));
  }

  bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  List<DateTime> _weekDays(DateTime anchor) {
    final start = _startOfWeek(anchor);
    return List.generate(7, (i) => start.add(Duration(days: i)));
  }

  List<FamilyEvent> _eventsForDay(List<FamilyEvent> events, DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));
    return events.where((e) => !e.startsAt.isBefore(start) && e.startsAt.isBefore(end)).toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final controller = ref.read(logisticsControllerProvider.notifier);
    ref.watch(logisticsControllerProvider);
    final events = controller.visibleEvents;

    final week = _weekDays(_selectedDay);
    final weekStart = week.first;
    final selectedDayEvents = _eventsForDay(events, _selectedDay);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Previous week',
              onPressed: () => setState(() => _selectedDay = _selectedDay.subtract(const Duration(days: 7))),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                _month.format(_selectedDay),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Urbanist'
                ),
                textAlign: TextAlign.center,
              ),
            ),
            IconButton(
              tooltip: 'Next week',
              onPressed: () => setState(() => _selectedDay = _selectedDay.add(const Duration(days: 7))),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Week of ${_month.format(weekStart)}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              height: 110,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final day in week) ...[
                    Expanded(
                      child: _WeekDayColumn(
                        day: day,
                        selected: _isSameDay(day, _selectedDay),
                        header: _dow.format(day),
                        onTapHeader: () => setState(() => _selectedDay = day),
                        eventColors: _eventsForDay(events, day)
                            .map((e) => Color(controller.childById(e.childId)?.colorValue ?? scheme.primary.toARGB32()))
                            .toList(),
                      ),
                    ),
                    if (day != week.last) const SizedBox(width: 10),
                  ],
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 14),
        SectionHeader(
          title: 'Agenda',
          subtitle: _dayLabel.format(_selectedDay),
        ),
        const SizedBox(height: 10),
        if (selectedDayEvents.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'No events for this day.',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ),
          )
        else
          ...selectedDayEvents.map((e) {
            final child = controller.childById(e.childId);
            final childName = child?.name ?? 'Child';
            final childColor = Color(child?.colorValue ?? scheme.primary.toARGB32());
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: EventCard(
                  childName: childName,
                  childColor: childColor,
                  title: e.title,
                  timeLabel: '${_time.format(e.startsAt)} – ${_time.format(e.endsAt)}',
                  location: e.location,
                  responsibleLabel: e.responsibleLabel,
                  onTap: () {
                    showModalBottomSheet<void>(
                      context: context,
                      showDragHandle: true,
                      builder: (context) {
                        return Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                              const SizedBox(height: 6),
                              Text(
                                '$childName • ${_time.format(e.startsAt)} • ${e.location}',
                                style: TextStyle(color: scheme.onSurfaceVariant),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  const Icon(Icons.verified_user_outlined, size: 18),
                                  const SizedBox(width: 8),
                                  Text('Responsible: ${e.responsibleLabel}', style: const TextStyle(fontWeight: FontWeight.w700)),
                                ],
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('Close'),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _WeekDayColumn extends StatelessWidget {
  const _WeekDayColumn({
    required this.day,
    required this.selected,
    required this.header,
    required this.onTapHeader,
    required this.eventColors,
  });

  final DateTime day;
  final bool selected;
  final String header;
  final VoidCallback onTapHeader;
  final List<Color> eventColors;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = eventColors.length;
    final dots = eventColors.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTapHeader,
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: selected ? scheme.primary.withValues(alpha: 0.10) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? scheme.primary.withValues(alpha: 0.35) : scheme.outlineVariant.withValues(alpha: 0.70),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(header, style: TextStyle(color: selected ? scheme.primary : scheme.onSurfaceVariant, fontWeight: FontWeight.w800, fontSize: 12)),
                const SizedBox(height: 2),
                Text('${day.day}', style: TextStyle(color: selected ? scheme.primary : scheme.onSurface, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 22,
          child: Center(
            child: count == 0
                ? Text(
                    '—',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: scheme.onSurfaceVariant.withValues(alpha: 0.6)),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final c in dots) ...[
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(999)),
                        ),
                        const SizedBox(width: 6),
                      ],
                      if (count > dots.length)
                        Text(
                          '+${count - dots.length}',
                          style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w800, fontSize: 12),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}