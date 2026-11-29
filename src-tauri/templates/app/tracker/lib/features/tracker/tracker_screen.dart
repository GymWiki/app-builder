import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/design.dart';
import 'tracker_controller.dart';
import 'widgets/entry_tile.dart';

class TrackerScreen extends ConsumerWidget {
  const TrackerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(trackerProvider);
    final controller = ref.read(trackerProvider.notifier);
    return AppPage(
      title: '__APP_NAME__',
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
        children: [
          AppSection(
            title: 'Today',
            children: [
              Wrap(
                spacing: AppSpace.sm,
                runSpacing: AppSpace.sm,
                children: [
                  for (final thing in trackedThings)
                    AppChip('$thing · ${controller.countToday(thing)}', icon: Icons.add, onTap: () => controller.log(thing)),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          AppSection(
            title: 'History',
            children: [
              if (entries.isEmpty)
                const AppEmptyState(icon: Icons.history, title: 'Nothing logged yet', message: 'Tap a chip above to log something.'),
              for (final e in entries) EntryTile(entry: e),
            ],
          ),
        ],
      ),
    );
  }
}
