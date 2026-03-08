import 'package:flutter/material.dart';
import 'dart:io';

class AvatarCircle extends StatelessWidget {
  const AvatarCircle({
    super.key,
    required this.label,
    required this.color,
    this.size = 40,
    this.photoPath,
  });

  final String label;
  final Color color;
  final double size;
  final String? photoPath;

  @override
  Widget build(BuildContext context) {
    final letter = label.trim().isEmpty ? '?' : label.trim().characters.first.toUpperCase();
    final ImageProvider? bg = switch (photoPath) {
      final p? when File(p).existsSync() => FileImage(File(p)),
      _ => null,
    };
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: color.withValues(alpha: 0.16),
      foregroundColor: color,
      backgroundImage: bg,
      child: bg == null ? Text(letter, style: const TextStyle(fontWeight: FontWeight.w800)) : null,
    );
  }
}

