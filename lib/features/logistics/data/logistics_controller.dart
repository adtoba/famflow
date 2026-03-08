import 'package:collection/collection.dart';
import 'package:famflow/features/children/domain/child.dart';
import 'package:famflow/features/events/domain/family_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

@immutable
class LogisticsState {
  const LogisticsState({
    required this.families,
    required this.selectedFamilyId,
    required this.children,
    required this.events,
    required this.myLabel,
  });

  final List<FamilySummary> families;
  final String selectedFamilyId;
  final List<Child> children;
  final List<FamilyEvent> events;
  final String myLabel;

  LogisticsState copyWith({
    List<FamilySummary>? families,
    String? selectedFamilyId,
    List<Child>? children,
    List<FamilyEvent>? events,
    String? myLabel,
  }) {
    return LogisticsState(
      families: families ?? this.families,
      selectedFamilyId: selectedFamilyId ?? this.selectedFamilyId,
      children: children ?? this.children,
      events: events ?? this.events,
      myLabel: myLabel ?? this.myLabel,
    );
  }
}

@immutable
class FamilySummary {
  const FamilySummary({required this.id, required this.name});
  final String id;
  final String name;
}

final logisticsControllerProvider = NotifierProvider<LogisticsController, LogisticsState>(() {
  return LogisticsController();
});

class LogisticsController extends Notifier<LogisticsState> {
  static const _uuid = Uuid();

  @override
  LogisticsState build() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // PRD accent colors.
    const familyAId = 'f1';
    const familyBId = 'f2';
    const familyA = FamilySummary(id: familyAId, name: 'Parker Family');
    const familyB = FamilySummary(id: familyBId, name: 'Wetherby Crew');

    const childA = Child(id: 'c1', familyId: familyAId, name: 'Tom', colorValue: 0xFFFF9F43); // orange
    const childB = Child(id: 'c2', familyId: familyAId, name: 'Mia', colorValue: 0xFF00B8A9); // teal
    const childC = Child(id: 'c3', familyId: familyBId, name: 'Leo', colorValue: 0xFFFF6B81); // pink

    return LogisticsState(
      myLabel: 'You',
      families: const [familyA, familyB],
      selectedFamilyId: familyA.id,
      children: const [childA, childB, childC],
      events: [
        FamilyEvent(
          id: 'e1',
          familyId: familyAId,
          title: 'Football training',
          childId: childA.id,
          startsAt: today.add(const Duration(days: 1, hours: 18)),
          endsAt: today.add(const Duration(days: 1, hours: 19, minutes: 30)),
          location: 'Wetherby Sports Centre',
          responsibleLabel: 'Dad',
          notes: 'Bring boots + water.',
        ),
        FamilyEvent(
          id: 'e2',
          familyId: familyAId,
          title: 'Dentist appointment',
          childId: childA.id,
          startsAt: today.add(const Duration(days: 2, hours: 9, minutes: 30)),
          endsAt: today.add(const Duration(days: 2, hours: 10, minutes: 0)),
          location: 'City Dental',
          responsibleLabel: 'You',
        ),
        FamilyEvent(
          id: 'e3',
          familyId: familyAId,
          title: 'Birthday party',
          childId: childA.id,
          startsAt: today.add(const Duration(days: 4, hours: 14)),
          endsAt: today.add(const Duration(days: 4, hours: 16)),
          location: 'Green Park',
          responsibleLabel: 'Mum',
        ),
        FamilyEvent(
          id: 'e4',
          familyId: familyBId,
          title: 'Swimming lesson',
          childId: childA.id,
          startsAt: today.add(const Duration(days: 1, hours: 7, minutes: 30)),
          endsAt: today.add(const Duration(days: 1, hours: 8, minutes: 15)),
          location: 'Leisure Centre',
          responsibleLabel: 'You',
        ),
      ]..sort((a, b) => a.startsAt.compareTo(b.startsAt)),
    );
  }

  void selectFamily(String familyId) {
    if (familyId == state.selectedFamilyId) return;
    state = state.copyWith(selectedFamilyId: familyId);
  }

  FamilySummary get selectedFamily =>
      state.families.firstWhereOrNull((f) => f.id == state.selectedFamilyId) ?? state.families.first;

  List<Child> get visibleChildren => state.children.where((c) => c.familyId == state.selectedFamilyId).toList();

  List<FamilyEvent> get visibleEvents => state.events.where((e) => e.familyId == state.selectedFamilyId).toList();

  Child? childById(String childId) => state.children.firstWhereOrNull((c) => c.id == childId);

  List<FamilyEvent> eventsForChild(String childId) =>
      visibleEvents.where((e) => e.childId == childId).sortedBy((e) => e.startsAt);

  List<FamilyEvent> upcomingEvents({required DateTime from, Duration window = const Duration(days: 14)}) {
    final end = from.add(window);
    return visibleEvents
        .where((e) => !e.startsAt.isBefore(from) && e.startsAt.isBefore(end))
        .sortedBy((e) => e.startsAt);
  }

  List<FamilyEvent> myResponsibilities({required DateTime from, Duration window = const Duration(days: 7)}) {
    final end = from.add(window);
    return visibleEvents
        .where((e) => e.responsibleLabel == state.myLabel && !e.startsAt.isBefore(from) && e.startsAt.isBefore(end))
        .sortedBy((e) => e.startsAt);
  }

  void addChild({required String name, required int colorValue, String? photoPath}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final child = Child(
      id: _uuid.v4(),
      familyId: state.selectedFamilyId,
      name: trimmed,
      colorValue: colorValue,
      photoUrl: photoPath,
    );
    state = state.copyWith(children: [...state.children, child]);
  }

  void addEvent({
    required String title,
    required String childId,
    required DateTime startsAt,
    required DateTime endsAt,
    required String location,
    required String responsibleLabel,
    String? notes,
  }) {
    final event = FamilyEvent(
      id: _uuid.v4(),
      familyId: state.selectedFamilyId,
      title: title.trim(),
      childId: childId,
      startsAt: startsAt,
      endsAt: endsAt,
      location: location.trim(),
      responsibleLabel: responsibleLabel.trim(),
      notes: notes?.trim().isEmpty ?? true ? null : notes!.trim(),
    );
    final next = [...state.events, event]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    state = state.copyWith(events: next);
  }
}

