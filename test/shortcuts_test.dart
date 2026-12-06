import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prompt_generator/core/router/app_router.dart';

import 'helpers.dart';

void main() {
  testWidgets('Ctrl+K membuka Cari, Ctrl+N kembali ke Buat', (tester) async {
    final c = await pumpApp(tester, size: const Size(1200, 800));
    final router = c.read(routerProvider);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, Routes.search);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, Routes.create);
  });
}
