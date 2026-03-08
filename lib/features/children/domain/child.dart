import 'package:flutter/foundation.dart';

@immutable
class Child {
  const Child({
    required this.id,
    required this.familyId,
    required this.name,
    required this.colorValue,
    this.photoUrl,
  });

  final String id;
  final String familyId;
  final String name;
  final int colorValue;
  final String? photoUrl;
}

