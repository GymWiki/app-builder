import 'package:flutter/material.dart';

import 'core/design/components.dart';
import 'core/design/kits/fresh_kit.dart';
import 'core/design/kits/ios_kit.dart';
import 'reference/reference_screens.dart';

const kits = <String, AppKit>{'fresh': FreshKit(), 'ios': IosKit()};

/// Referentie-app: `?kit=fresh|ios&mode=light|dark&screen=list|detail|...&seed=0D9488&scale=1.5`.
void main() {
  final q = Uri.base.queryParameters;
  final kit = kits[q['kit']] ?? const FreshKit();
  final dark = q['mode'] == 'dark';
  final seed = Color(int.tryParse('FF${q['seed'] ?? '0D9488'}', radix: 16) ?? 0xFF0D9488);
  final scale = double.tryParse(q['scale'] ?? '') ?? 1.0;
  final tokens = AppTokens.fromSeed(seed, dark ? Brightness.dark : Brightness.light, radius: kit.id == 'ios' ? 10 : 12);
  runApp(AppKitScope(
    kit: kit,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: kit.theme(tokens),
      home: Builder(builder: (c) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: referenceScreen(q['screen'] ?? 'list'))),
    ),
  ));
}
