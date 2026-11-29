import 'package:flutter/material.dart';

import '../../../core/design/design.dart';
import '../../../core/models/checklist_item.dart';

class ChecklistItemTile extends StatelessWidget {
  const ChecklistItemTile({super.key, required this.item, required this.onToggle, required this.onRemove});

  final ChecklistItem item;
  final VoidCallback onToggle;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Dismissible(
      key: ObjectKey(item),
      background: ColoredBox(color: t.danger),
      onDismissed: (_) => onRemove(),
      child: AppListTile(
        title: item.title,
        leading: Icon(item.done ? Icons.check_circle : Icons.radio_button_unchecked, color: item.done ? t.success : t.textMuted),
        onTap: onToggle,
      ),
    );
  }
}
