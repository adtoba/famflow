import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:famflow/features/logistics/data/logistics_controller.dart';
import 'package:famflow/ui/components/avatar_circle.dart';
import 'package:famflow/ui/components/child_card.dart';
import 'package:famflow/ui/components/empty_state_card.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';

class ChildrenPage extends ConsumerStatefulWidget {
  const ChildrenPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ChildrenPageState();
}

class _ChildrenPageState extends ConsumerState<ChildrenPage> {
  Future<void> _addChild() async {
    final scheme = Theme.of(context).colorScheme;
    final nameController = TextEditingController();
    final picker = ImagePicker();
    var selected = const [
      0xFFFF9F43, // orange
      0xFF2ECC71, // green
      0xFFFF6B81, // pink
      0xFF00B8A9, // teal
      0xFF7C5CFF, // purple
    ].first;
    String? photoPath;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 8,
            bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: StatefulBuilder(
            builder: (context, setLocalState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Add child',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Text('Photo', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      AvatarCircle(
                        label: nameController.text.trim().isEmpty ? 'Child' : nameController.text.trim(),
                        color: Color(selected),
                        size: 52,
                        photoPath: photoPath,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final img = await picker.pickImage(
                              source: ImageSource.gallery,
                              imageQuality: 85,
                              maxWidth: 1024,
                            );
                            if (img == null) return;
                            setLocalState(() => photoPath = img.path);
                          },
                          icon: const Icon(Icons.photo_library_outlined),
                          label: Text(photoPath == null ? 'Choose photo' : 'Change photo'),
                        ),
                      ),
                      if (photoPath != null) ...[
                        const SizedBox(width: 10),
                        IconButton(
                          tooltip: 'Remove photo',
                          onPressed: () => setLocalState(() => photoPath = null),
                          icon: Icon(Icons.close, color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameController,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(hintText: 'Child name'),
                    onChanged: (_) => setLocalState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Text('Color', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final c in const [
                        0xFFFF9F43,
                        0xFF2ECC71,
                        0xFFFF6B81,
                        0xFF00B8A9,
                        0xFF7C5CFF,
                      ])
                        _ColorDot(
                          color: Color(c),
                          selected: c == selected,
                          onTap: () => setLocalState(() => selected = c),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      final name = nameController.text.trim();
                      if (name.isEmpty) return;
                      ref.read(logisticsControllerProvider.notifier).addChild(
                            name: name,
                            colorValue: selected,
                            photoPath: photoPath,
                          );
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(content: Text('Added "$name"')),
                      );
                    },
                    child: const Text('Add child'),
                  ),
                ],
              );
            },
          ),
        );
      },
    );

    nameController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(logisticsControllerProvider);
    final controller = ref.read(logisticsControllerProvider.notifier);
    final now = DateTime.now();
    final children = controller.visibleChildren;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (children.isEmpty)
          EmptyStateCard(
            icon: Icons.child_care_outlined,
            title: 'No children yet',
            body: 'Add a child to start organising events and responsibilities.',
            primaryAction: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _addChild,
                icon: const Icon(Icons.add),
                label: const Text('Add Child'),
              ),
            ),
          )
        else
          ...children.map((c) {
            final upcomingCount = controller.eventsForChild(c.id).where((e) => !e.endsAt.isBefore(now)).length;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: ChildCard(
                  name: c.name,
                  color: Color(c.colorValue),
                  upcomingCount: upcomingCount,
                  photoPath: c.photoUrl,
                  onTap: () => context.push('/children/${c.id}'),
                ),
              ),
            );
          }),

        const SizedBox(height: 4),
        if (children.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: 12 + MediaQuery.of(context).padding.bottom),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _addChild,
                icon: const Icon(Icons.add),
                label: const Text('Add Child'),
              ),
            ),
          ),
      ],
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({required this.color, required this.selected, required this.onTap});

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? scheme.onSurface : Colors.transparent,
            width: 2,
          ),
        ),
      ),
    );
  }
}