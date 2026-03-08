import 'package:flutter/foundation.dart';

@immutable
class FamilyEvent {
  const FamilyEvent({
    required this.id,
    required this.familyId,
    required this.title,
    required this.childId,
    required this.startsAt,
    required this.endsAt,
    required this.location,
    required this.responsibleLabel,
    this.notes,
  });

  final String id;
  final String familyId;
  final String title;
  final String childId;
  final DateTime startsAt;
  final DateTime endsAt;
  final String location;
  final String responsibleLabel;
  final String? notes;
}

