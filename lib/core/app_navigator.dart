// lib/core/app_navigator.dart
//
// Global navigator handle so services (badge banner, notification taps) can
// push screens or insert overlays without a BuildContext.

import 'package:flutter/material.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();
