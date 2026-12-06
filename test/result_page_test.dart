import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prompt_generator/core/router/app_router.dart';
import 'package:prompt_generator/features/library/providers.dart';
import 'package:prompt_generator/features/result/providers.dart';

import 'helpers.dart';

Future<void> _goManual(WidgetTester tester, container) async {
  container.read(resultProvider.notifier).startBlank();
  container.read(routerProvider).go(Routes.manual);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Mode Manual lebar 1200: ketik Tugas -> pratinjau terisi', (
    tester,
  ) async {
    final c = await pumpApp(tester, size: const Size(1200, 800));
    await _goManual(tester, c);

    // Enam kartu terlihat sekaligus; pratinjau berdampingan.
    expect(find.text('Peran'), findsWidgets);
    expect(find.text('Pratinjau'), findsOneWidget);

    final fields = find.byType(TextField);
    // [0]=judul, [1..6]=enam kartu. Task = indeks 3.
    await tester.enterText(fields.at(3), 'Ringkas artikel ini');
    await tester.pump(const Duration(milliseconds: 100));

    expect(c.read(promptTextProvider), '# Tugas\nRingkas artikel ini');
    expect(find.textContaining('# Tugas'), findsOneWidget);

    // Autosave ke Library setelah debounce.
    await tester.pump(const Duration(seconds: 1));
    final lib = c.read(libraryProvider);
    expect(lib, hasLength(1));
    expect(lib.first.title, 'Ringkas artikel ini');
  });

  testWidgets('Mode Manual lebar 400: tab Kartu/Pratinjau + FAB salin', (
    tester,
  ) async {
    final c = await pumpApp(tester, size: const Size(400, 800));
    await _goManual(tester, c);

    expect(find.text('Kartu'), findsOneWidget);
    expect(find.text('Pratinjau'), findsOneWidget);
    expect(find.text('Salin prompt'), findsOneWidget);

    // FAB nonaktif saat kosong.
    final fabFinder = find.widgetWithText(FloatingActionButton, 'Salin prompt');
    expect(tester.widget<FloatingActionButton>(fabFinder).onPressed, isNull);

    await tester.enterText(find.byType(TextField).at(3), 'Halo');
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.widget<FloatingActionButton>(fabFinder).onPressed, isNotNull);

    // Salin menaruh teks ke clipboard.
    String? clip;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clip = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    await tester.tap(fabFinder);
    await tester.pump(const Duration(milliseconds: 100));
    expect(clip, '# Tugas\nHalo');
    expect(find.text('Prompt tersalin'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Prompt kosong tidak masuk Library', (tester) async {
    final c = await pumpApp(tester);
    await _goManual(tester, c);
    await tester.pump(const Duration(seconds: 2));
    expect(c.read(libraryProvider), isEmpty);
  });

  testWidgets('Navigasi: shell berpindah ke Library dan kembali', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    c.read(routerProvider).go(Routes.library);
    await tester.pumpAndSettle();
    expect(
      find.text('Belum ada prompt. Mulai dari satu kalimat.'),
      findsOneWidget,
    );
    expect(c.read(routerProvider).state.uri.path, Routes.library);
  });
}
