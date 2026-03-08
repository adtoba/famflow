import 'package:famflow/ui/components/avatar_circle.dart';
import 'package:flutter/material.dart';

class ChildCard extends StatelessWidget {
  const ChildCard({
    super.key,
    required this.name,
    required this.color,
    required this.upcomingCount,
    this.photoPath,
    this.onTap,
  });

  final String name;
  final Color color;
  final int upcomingCount;
  final String? photoPath;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            AvatarCircle(label: name, color: color, size: 44, photoPath: photoPath),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(
                    '$upcomingCount upcoming events',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

