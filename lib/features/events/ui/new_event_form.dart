import 'package:famflow/features/logistics/data/logistics_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class NewEventForm extends ConsumerStatefulWidget {
  const NewEventForm({
    super.key,
    required this.onDone,
    this.includeTopTitle = true,
  });

  final VoidCallback onDone;
  final bool includeTopTitle;

  @override
  ConsumerState<NewEventForm> createState() => _NewEventFormState();
}

class _NewEventFormState extends ConsumerState<NewEventForm> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();

  String? _childId;
  String _responsible = 'You';
  DateTime _date = DateTime.now();
  TimeOfDay _start = const TimeOfDay(hour: 18, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 19, minute: 0);

  static final _day = DateFormat('EEE, d MMM yyyy');

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  DateTime _combine(DateTime date, TimeOfDay t) => DateTime(date.year, date.month, date.day, t.hour, t.minute);

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 1, 1, 1),
      lastDate: DateTime(now.year + 2, 12, 31),
      initialDate: _date,
    );
    if (picked == null) return;
    setState(() => _date = DateTime(picked.year, picked.month, picked.day));
  }

  Future<void> _pickStart() async {
    final picked = await showTimePicker(context: context, initialTime: _start);
    if (picked == null) return;
    setState(() => _start = picked);
  }

  Future<void> _pickEnd() async {
    final picked = await showTimePicker(context: context, initialTime: _end);
    if (picked == null) return;
    setState(() => _end = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final startsAt = _combine(_date, _start);
    final endsAt = _combine(_date, _end);
    if (!endsAt.isAfter(startsAt)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End time must be after start time.')),
      );
      return;
    }

    final childId = _childId;
    if (childId == null) return;

    ref.read(logisticsControllerProvider.notifier).addEvent(
          title: _titleController.text,
          childId: childId,
          startsAt: startsAt,
          endsAt: endsAt,
          location: _locationController.text,
          responsibleLabel: _responsible,
          notes: _notesController.text,
        );

    widget.onDone();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Event saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    ref.watch(logisticsControllerProvider);
    final controller = ref.read(logisticsControllerProvider.notifier);
    final children = controller.visibleChildren;
    _childId ??= children.isNotEmpty ? children.first.id : null;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (widget.includeTopTitle) ...[
            Text(
              'Create Event',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Fast input: fill the essentials and save.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Event Title', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _titleController,
                    autofocus: true,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(hintText: 'e.g. Football training'),
                    validator: (v) {
                      final t = v?.trim() ?? '';
                      if (t.isEmpty) return 'Please enter a title.';
                      if (t.length < 2) return 'Title is too short.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  Text('Child', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _childId,
                    items: [
                      for (final c in children)
                        DropdownMenuItem(
                          value: c.id,
                          child: Text(c.name),
                        ),
                    ],
                    onChanged: (v) => setState(() => _childId = v),
                    validator: (v) => v == null ? 'Select a child.' : null,
                    decoration: const InputDecoration(hintText: 'Select child'),
                  ),
                  const SizedBox(height: 14),

                  Text('Date', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(_day.format(_date)),
                  ),
                  const SizedBox(height: 14),

                  Text('Time', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickStart,
                          icon: const Icon(Icons.schedule),
                          label: Text('Start  ${_start.format(context)}'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickEnd,
                          icon: const Icon(Icons.schedule),
                          label: Text('End  ${_end.format(context)}'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Text('Location', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _locationController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(hintText: 'e.g. Wetherby Sports Centre'),
                  ),
                  const SizedBox(height: 14),

                  Text('Responsible Adult', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _responsible,
                    items: const [
                      DropdownMenuItem(value: 'You', child: Text('You')),
                      DropdownMenuItem(value: 'Mum', child: Text('Mum')),
                      DropdownMenuItem(value: 'Dad', child: Text('Dad')),
                      DropdownMenuItem(value: 'Guardian', child: Text('Guardian')),
                    ],
                    onChanged: (v) => setState(() => _responsible = v ?? 'You'),
                    decoration: const InputDecoration(hintText: 'Select responsible'),
                  ),
                  const SizedBox(height: 14),

                  Text('Notes (optional)', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _notesController,
                    minLines: 3,
                    maxLines: 5,
                    decoration: const InputDecoration(hintText: 'Anything to remember?'),
                  ),
                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.check),
                      label: const Text('Save Event'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Smart “share text → detect event” will be added later.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

