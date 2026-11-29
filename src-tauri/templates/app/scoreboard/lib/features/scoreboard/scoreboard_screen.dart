import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/design.dart';
import 'scoreboard_controller.dart';
import 'widgets/player_card.dart';

class ScoreboardScreen extends ConsumerWidget {
  const ScoreboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(scoreboardProvider);
    final controller = ref.read(scoreboardProvider.notifier);
    return AppPage(
      title: '__APP_NAME__',
      actions: [
        AppIconButton(icon: Icons.restart_alt, tooltip: 'Reset scores', onPressed: controller.reset),
      ],
      body: players.isEmpty
          ? const AppEmptyState(icon: Icons.groups_outlined, title: 'No players', message: 'Add players to start counting.')
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
              children: [
                for (var i = 0; i < players.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.md),
                    child: PlayerCard(player: players[i], onChange: (delta) => controller.change(i, delta)),
                  ),
              ],
            ),
    );
  }
}
