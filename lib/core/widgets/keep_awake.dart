import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Stops the screen from turning off while [child] is shown.
class KeepAwake extends StatefulWidget {
  const KeepAwake({super.key, required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  State<KeepAwake> createState() => _KeepAwakeState();
}

class _KeepAwakeState extends State<KeepAwake> {
  @override
  void initState() {
    super.initState();
    if (widget.enabled) unawaited(_set(true));
  }

  @override
  void didUpdateWidget(KeepAwake old) {
    super.didUpdateWidget(old);
    if (old.enabled != widget.enabled) unawaited(_set(widget.enabled));
  }

  @override
  void dispose() {
    if (widget.enabled) unawaited(_set(false));
    super.dispose();
  }

  /// Reading goes on as usual on a device that refuses.
  static Future<void> _set(bool on) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } catch (e) {
      debugPrint('Keep awake ($on): $e');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
