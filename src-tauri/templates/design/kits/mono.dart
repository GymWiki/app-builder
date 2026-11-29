import 'package:flutter/material.dart';

import 'kit_base.dart';
import 'tokens.dart';

/// "Studio Mono": scherpe hoeken, vlakke vlakken zonder schaduw en duidelijke randen. Zakelijk en strak.
class ActiveKit extends MaterialKitBase {
  const ActiveKit();
  @override
  String get id => 'mono';
  @override
  ThemeData theme(AppTokens t) => materialThemeFrom(t.copyWith(radiusMd: 4, flat: true));
}
