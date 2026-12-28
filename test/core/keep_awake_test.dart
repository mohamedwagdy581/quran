import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/widgets/keep_awake.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

class _Screen extends WakelockPlusPlatformInterface {
  final calls = <bool>[];
  bool broken = false;

  @override
  bool get isMock => true;

  @override
  Future<bool> get enabled async => calls.lastOrNull ?? false;

  @override
  Future<void> toggle({required bool enable}) async {
    if (broken) throw StateError('no wakelock');
    calls.add(enable);
  }
}

void main() {
  late _Screen screen;
  setUp(() => wakelockPlusPlatformInstance = screen = _Screen());

  Widget page(bool on) => KeepAwake(enabled: on, child: const SizedBox());

  testWidgets('on while shown, off when left', (t) async {
    await t.pumpWidget(page(true));
    expect(screen.calls, [true]);
    await t.pumpWidget(const SizedBox());
    expect(screen.calls, [true, false]);
  });

  testWidgets('follows the setting, and does nothing while it is off', (t) async {
    await t.pumpWidget(page(false));
    expect(screen.calls, isEmpty);
    await t.pumpWidget(page(true));
    await t.pumpWidget(page(false));
    expect(screen.calls, [true, false]);
    await t.pumpWidget(const SizedBox());
    expect(screen.calls, [true, false]);
  });

  testWidgets('a device that refuses does not break the page', (t) async {
    screen.broken = true;
    await t.pumpWidget(page(true));
    await t.pump();
    expect(t.takeException(), isNull);
  });
}
