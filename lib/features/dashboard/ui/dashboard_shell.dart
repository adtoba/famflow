import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:famflow/features/logistics/data/logistics_controller.dart';

class DashboardShell extends ConsumerWidget {
  const DashboardShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titles = ['Home', 'Calendar', 'Children', 'Settings'];
    final currentIndex = navigationShell.currentIndex;
    final logistics = ref.watch(logisticsControllerProvider);
    final logisticsController = ref.read(logisticsControllerProvider.notifier);
    final selectedFamily = logistics.families.isEmpty
        ? null
        : logistics.families.firstWhere(
            (f) => f.id == logistics.selectedFamilyId,
            orElse: () => logistics.families.first,
          );

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(
          titles[currentIndex],
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            fontFamily: 'Urbanist'
          ),
        ),
        actions: [
          if (selectedFamily != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: PopupMenuButton<String>(
                initialValue: logistics.selectedFamilyId,
                onSelected: logisticsController.selectFamily,
                itemBuilder: (context) {
                  return [
                    for (final f in logistics.families)
                      PopupMenuItem<String>(
                        value: f.id,
                        child: Text(f.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                  ];
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.group_outlined, size: 18),
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 150),
                        child: Text(
                          selectedFamily.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.expand_more, size: 18),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: navigationShell,
      // floatingActionButton: FloatingActionButton.extended(
      //   onPressed: () {
      //     context.push('/event/new');
          // showModalBottomSheet<void>(
          //   context: context,
          //   isScrollControlled: true,
          //   showDragHandle: true,
          //   builder: (context) {
          //     return SafeArea(
          //       top: false,
          //       child: NewEventForm(
          //         onDone: () => Navigator.of(context).pop(),
          //       ),
          //     );
          //   },
          // );
      //   },
      //   icon: const Icon(Icons.add),
      //   label: const Text('Add Event'),
      // ),
      // floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(index),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          const NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Calendar'),
          const NavigationDestination(icon: Icon(Icons.child_care_outlined), selectedIcon: Icon(Icons.child_care), label: 'Children'),
          const NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}