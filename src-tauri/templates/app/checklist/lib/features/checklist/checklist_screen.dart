import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/design.dart';
import 'checklist_controller.dart';
import 'widgets/checklist_item_tile.dart';

class ChecklistScreen extends ConsumerStatefulWidget {
  const ChecklistScreen({super.key});

  @override
  ConsumerState<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends ConsumerState<ChecklistScreen> {
  final TextEditingController _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add() {
    ref.read(checklistProvider.notifier).add(_input.text);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(checklistProvider);
    final controller = ref.read(checklistProvider.notifier);
    return AppPage(
      title: '__APP_NAME__',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
            child: Row(
              children: [
                Expanded(child: AppTextField(label: 'New item', controller: _input)),
                const SizedBox(width: AppSpace.sm),
                AppIconButton(icon: Icons.add, tooltip: 'Add item', filled: true, onPressed: _add),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const AppEmptyState(icon: Icons.check_circle_outline, title: 'Nothing to do', message: 'Nice! Add something above.')
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) => ChecklistItemTile(
                      item: items[index],
                      onToggle: () => controller.toggle(index),
                      onRemove: () => controller.removeAt(index),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
