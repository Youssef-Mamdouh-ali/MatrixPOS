import 'package:flutter/material.dart';

import '../../layout_screen.dart';
import 'lock_screen.dart';

class AppGate extends StatefulWidget {
  const AppGate({super.key});

  @override
  State<AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<AppGate> {
  bool _unlocked = false;

  @override
  Widget build(BuildContext context) {
    if (!_unlocked) {
      return LockScreen(onUnlocked: () => setState(() => _unlocked = true));
    }

    return LayoutScreen(onLock: () => setState(() => _unlocked = false));
  }
}
