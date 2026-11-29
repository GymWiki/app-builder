import 'package:flutter/material.dart';

import '../../core/design/design.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppPage(
      title: '__APP_NAME__',
      body: AppEmptyState(
        icon: Icons.auto_awesome_outlined,
        title: 'Your app starts here',
        message: 'Tell Studio what it should do.',
      ),
    );
  }
}
