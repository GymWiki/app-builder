import 'package:flutter/material.dart';

import 'core/design/design.dart';
import 'core/navigation/app_router.dart';
import 'core/theme/app_theme.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '__APP_NAME__',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: appRouter,
      builder: (context, child) => AppKitScope(
        kit: activeKit,
        child: activeKit.wrap(context, designTokens(Theme.of(context).brightness), child ?? const SizedBox.shrink()),
      ),
    );
  }
}
