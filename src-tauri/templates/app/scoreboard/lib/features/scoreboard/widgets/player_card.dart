import 'package:flutter/material.dart';

import '../../../core/design/design.dart';
import '../../../core/models/player.dart';

class PlayerCard extends StatelessWidget {
  const PlayerCard({super.key, required this.player, required this.onChange});

  final Player player;
  final void Function(int delta) onChange;

  @override
  Widget build(BuildContext context) {
    final text = context.tokens.textTheme;
    return AppCard(
      child: Column(
        children: [
          Text(player.name, style: text.titleLarge),
          Text('${player.score}', style: text.displaySmall),
          const SizedBox(height: AppSpace.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIconButton(icon: Icons.remove, tooltip: 'Minus one', onPressed: () => onChange(-1)),
              const SizedBox(width: AppSpace.md),
              AppIconButton(icon: Icons.add, tooltip: 'Plus one', filled: true, onPressed: () => onChange(1)),
            ],
          ),
        ],
      ),
    );
  }
}
