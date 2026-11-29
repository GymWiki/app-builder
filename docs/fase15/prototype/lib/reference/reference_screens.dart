import 'package:flutter/material.dart';

import '../core/design/components.dart';

const _destinations = [
  AppDestination('Home', Icons.home_rounded),
  AppDestination('Items', Icons.list_alt_rounded),
  AppDestination('Settings', Icons.settings_rounded),
];

const _items = [
  ('Anna de Vries', 'Won 4 of 5 games', '24', AppTone.success),
  ('Bram Jansen', 'Won 3 of 5 games', '19', AppTone.primary),
  ('Cleo Bakker', 'Won 2 of 5 games', '15', AppTone.neutral),
  ('Daan Visser', 'Won 1 of 5 games', '9', AppTone.warning),
  ('Eva Mulder', 'No games yet', '0', AppTone.neutral),
];

/// De referentieschermen die elke kit moet kunnen tonen. Ze gebruiken alleen wrappers en tokens.
Widget referenceScreen(String name) => switch (name) {
      'list' => const _ListScreen(),
      'detail' => const _DetailScreen(),
      'form' => const _FormScreen(),
      'settings' => const _SettingsScreen(),
      'empty' => const _EmptyScreen(),
      'loading' => const _LoadingScreen(),
      'error' => const _ErrorScreen(),
      'dialog' => const _DialogScreen(),
      'sheet' => const _SheetScreen(),
      _ => const _ListScreen(),
    };

const screenNames = ['list', 'detail', 'form', 'settings', 'empty', 'loading', 'error', 'dialog', 'sheet'];

class _Shell extends StatelessWidget {
  const _Shell({required this.title, required this.index, required this.body, this.floating});
  final String title;
  final int index;
  final Widget body;
  final Widget? floating;
  @override
  Widget build(BuildContext context) =>
      AppScaffold(title: title, destinations: _destinations, index: index, onDestination: (_) {}, body: body, floating: floating);
}

class _ListScreen extends StatelessWidget {
  const _ListScreen();
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return _Shell(
      title: 'Scoreboard',
      index: 1,
      body: ListView(children: [
        const SizedBox(height: AppSpace.sm),
        const Wrap(spacing: AppSpace.sm, runSpacing: AppSpace.sm, children: [AppChip('All', selected: true), AppChip('This week', icon: Icons.calendar_today_rounded), AppChip('Friends', icon: Icons.group_rounded)]),
        AppSection(title: 'Players', children: [
          for (final i in _items)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.sm),
              child: AppCard(
                onTap: () {},
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.sm),
                child: AppListTile(
                  title: i.$1,
                  subtitle: i.$2,
                  leading: CircleAvatar(radius: 22, backgroundColor: t.primarySoft, child: Text(i.$1[0], style: t.textTheme.titleMedium?.copyWith(color: t.onPrimarySoft))),
                  trailing: AppBadge('${i.$3} pts', tone: i.$4),
                ),
              ),
            ),
        ]),
      ]),
      floating: null,
    );
  }
}

class _DetailScreen extends StatelessWidget {
  const _DetailScreen();
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return _Shell(
      title: 'Anna de Vries',
      index: 1,
      body: ListView(children: [
        const SizedBox(height: AppSpace.md),
        AppCard(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              CircleAvatar(radius: 28, backgroundColor: t.primarySoft, child: Text('A', style: t.textTheme.headlineSmall?.copyWith(color: t.onPrimarySoft))),
              const SizedBox(width: AppSpace.md),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Anna de Vries', style: t.textTheme.headlineSmall), Text('Member since March', style: t.textTheme.bodySmall)])),
              const AppBadge('Leader', tone: AppTone.success),
            ]),
            const SizedBox(height: AppSpace.lg),
            Text('24 points', style: t.textTheme.displaySmall),
            Text('Won 4 of the last 5 games. Best streak: 3 wins in a row.', style: t.textTheme.bodyMedium?.copyWith(color: t.textMuted)),
          ]),
        ),
        AppSection(title: 'Recent games', children: [
          for (final g in const [('Carcassonne', 'Friday', '+6'), ('Catan', 'Last week', '+4'), ('Azul', '2 weeks ago', '+0')])
            AppListTile(title: g.$1, subtitle: g.$2, trailing: Text(g.$3, style: t.textTheme.titleMedium)),
        ]),
        const SizedBox(height: AppSpace.md),
        AppButton('Add a game', icon: Icons.add_rounded, full: true, onPressed: () {}),
        const SizedBox(height: AppSpace.sm),
        AppButton('Remove player', kind: AppButtonKind.text, full: true, onPressed: () {}),
      ]),
    );
  }
}

class _FormScreen extends StatelessWidget {
  const _FormScreen();
  @override
  Widget build(BuildContext context) => _Shell(
        title: 'New player',
        index: 1,
        body: ListView(children: [
          const SizedBox(height: AppSpace.lg),
          const AppTextField(label: 'Name', hint: 'For example Anna'),
          const SizedBox(height: AppSpace.md),
          const AppTextField(label: 'Email', hint: 'anna@example.com', errorText: 'That does not look like an email address'),
          const SizedBox(height: AppSpace.md),
          AppSwitchTile(title: 'Send reminders', subtitle: 'A nudge before game night', value: true, onChanged: (_) {}),
          const SizedBox(height: AppSpace.lg),
          AppButton('Save player', full: true, onPressed: () {}),
          const SizedBox(height: AppSpace.sm),
          AppButton('Cancel', kind: AppButtonKind.secondary, full: true, onPressed: () {}),
        ]),
      );
}

class _SettingsScreen extends StatelessWidget {
  const _SettingsScreen();
  @override
  Widget build(BuildContext context) => _Shell(
        title: 'Settings',
        index: 2,
        body: ListView(children: [
          AppSection(title: 'Appearance', children: [
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.xs),
              child: Column(children: [
                AppSwitchTile(title: 'Dark mode', subtitle: 'Follow the phone', value: true, onChanged: (_) {}),
                AppSwitchTile(title: 'Large text', value: false, onChanged: (_) {}),
              ]),
            ),
          ]),
          AppSection(title: 'Account', children: [
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.xs),
              child: Column(children: [
                AppListTile(title: 'Profile', subtitle: 'Name and photo', leading: const Icon(Icons.person_rounded), onTap: () {}),
                AppListTile(title: 'Notifications', leading: const Icon(Icons.notifications_rounded), onTap: () {}),
                AppListTile(title: 'About', leading: const Icon(Icons.info_rounded), onTap: () {}),
              ]),
            ),
          ]),
        ]),
      );
}

class _EmptyScreen extends StatelessWidget {
  const _EmptyScreen();
  @override
  Widget build(BuildContext context) => _Shell(
        title: 'Scoreboard',
        index: 1,
        body: AppEmptyState(icon: Icons.emoji_events_rounded, title: 'No games yet', message: 'Add your first game and the ranking appears here.', actionLabel: 'Add a game', onAction: () {}),
      );
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();
  @override
  Widget build(BuildContext context) => const _Shell(title: 'Scoreboard', index: 1, body: AppLoading());
}

class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen();
  @override
  Widget build(BuildContext context) => _Shell(
        title: 'Scoreboard',
        index: 1,
        body: AppErrorState(title: 'Something went wrong', message: 'The scores could not be loaded. Check your connection and try again.', retryLabel: 'Try again', onRetry: () {}),
      );
}

class _DialogScreen extends StatefulWidget {
  const _DialogScreen();
  @override
  State<_DialogScreen> createState() => _DialogScreenState();
}

class _DialogScreenState extends State<_DialogScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => showAppDialog(context, title: 'Remove Anna?', message: 'Her scores will be removed from the ranking. This cannot be undone.', confirm: 'Remove', cancel: 'Keep', destructive: true));
  }

  @override
  Widget build(BuildContext context) => const _ListScreen();
}

class _SheetScreen extends StatefulWidget {
  const _SheetScreen();
  @override
  State<_SheetScreen> createState() => _SheetScreenState();
}

class _SheetScreenState extends State<_SheetScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => showAppSheet(context, title: 'Anna de Vries', actions: const [AppAction('Add a game', Icons.add_rounded), AppAction('Edit player', Icons.edit_rounded), AppAction('Remove player', Icons.delete_outline_rounded, destructive: true)]));
  }

  @override
  Widget build(BuildContext context) => const _ListScreen();
}
