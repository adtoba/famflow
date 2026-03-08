import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:famflow/features/events/ui/new_event_form.dart';
import 'package:famflow/app/providers.dart';

class EventPage extends ConsumerStatefulWidget {
  const EventPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _EventPageState();
}

class _EventPageState extends ConsumerState<EventPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Event'),
        automaticallyImplyLeading: true,
      ),
      body: NewEventForm(
        includeTopTitle: false,
        onDone: () {
          ref.read(sharedMediaProvider.notifier).state = const [];
          Navigator.of(context).pop();
        },
      ),
    );
  }
}