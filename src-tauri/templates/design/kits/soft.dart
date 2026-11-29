import 'package:flutter/material.dart';

import 'kit_base.dart';
import 'tokens.dart';

/// "Studio Soft": dezelfde Material-basis met extra ronde vormen (pillen), zachte schaduwen en veel lucht. Vriendelijk en toegankelijk.
class ActiveKit extends MaterialKitBase {
  const ActiveKit();
  @override
  String get id => 'soft';
  @override
  ThemeData theme(AppTokens t) => materialThemeFrom(t.copyWith(radiusMd: 22));
}
