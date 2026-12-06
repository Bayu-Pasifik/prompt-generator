import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prompt_generator/core/router/app_router.dart';
import 'package:prompt_generator/features/generator/domain/llm_provider.dart';
import 'package:prompt_generator/features/generator/domain/meta_prompt_builder.dart';
import 'package:prompt_generator/features/generator/generator_controller.dart';
import 'package:prompt_generator/features/generator/providers.dart';
import 'package:prompt_generator/features/library/providers.dart';
import 'package:prompt_generator/features/result/providers.dart';
import 'package:prompt_generator/features/settings/data/settings_repository.dart';

import 'helpers.dart';

class FakeProvider implements LlmProvider {
  FakeProvider(this.responses);

  /// Satu elemen per panggilan generate; elemen yang berupa LlmException
  /// dilempar sebagai error.
  final List<Object> responses;
  final calls = <({String system, String user})>[];
  int _i = 0;

  @override
  Stream<String> generate({
    required String system,
    required String user,
    required String model,
    int maxTokens = 4096,
  }) async* {
    calls.add((system: system, user: user));
    final r = responses[_i < responses.length ? _i : responses.length - 1];
    _i++;
    if (r is LlmException) throw r;
    final text = r as String;
    // Pecah jadi potongan kecil seperti streaming sungguhan.
    for (var k = 0; k < text.length; k += 17) {
      yield text.substring(k, k + 17 > text.length ? text.length : k + 17);
    }
  }

  @override
  Future<void> testConnection(String model) async {}
}

String _json({
  String title = 'Ringkasan berita',
  String type = 'writing',
  String role = 'Editor berita senior',
  String task = 'Ringkas artikel menjadi 3 paragraf',
  String constraints = 'Jangan menambah fakta',
}) => jsonEncode({
  'title': title,
  'detected_type': type,
  'role': role,
  'context': 'Blog teknologi untuk pembaca awam',
  'task': task,
  'format': '3 paragraf',
  'examples': '',
  'constraints': constraints,
});

Future<dynamic> _start(
  WidgetTester tester,
  FakeProvider fake, {
  Size size = const Size(1200, 2600),
}) async {
  final store = MemorySecureKeyStore();
  await store.write('sk-test');
  return pumpApp(
    tester,
    size: size,
    keyStore: store,
    extra: [
      llmBuilderProvider.overrideWithValue(() async => fake),
      metaPromptBuilderProvider.overrideWithValue(
        MetaPromptBuilder(loadAsset: (p) async => "PANDUAN $p"),
      ),
    ],
  );
}

Future<void> _submitIdea(WidgetTester tester, String idea) async {
  await tester.enterText(find.byType(TextField).first, idea);
  await tester.pump();
  await tester.tap(find.byTooltip('Buat').first);
  await _settle(tester);
}

void main() {
  testWidgets('Buat -> setujui privasi -> Hasil terisi -> Salin', (
    tester,
  ) async {
    final fake = FakeProvider([_json()]);
    final c = await _start(tester, fake);

    await _submitIdea(tester, 'ringkas artikel teknologi');
    // Dialog privasi muncul sekali.
    expect(find.text('Sebelum mulai'), findsOneWidget);
    await tester.tap(find.text('Lanjutkan'));
    await _settle(tester);

    expect(c.read(routerProvider).state.uri.path, Routes.result);
    final s = c.read(resultProvider);
    expect(s.status, GenStatus.idle);
    expect(s.record!.title, 'Ringkasan berita');
    expect(s.record!.type.id, 'writing'); // Auto -> terdeteksi
    expect(s.sections.role, 'Editor berita senior');
    expect(
      c.read(promptTextProvider),
      startsWith('# Peran\nEditor berita senior'),
    );

    // Request memuat ide dalam penanda data dan mode prompt.
    expect(
      fake.calls.single.user,
      contains('<ide_pengguna>\nringkas artikel teknologi'),
    );
    expect(fake.calls.single.user, contains('Mode: prompt'));

    // Tersimpan di Library.
    await tester.pump(const Duration(seconds: 1));
    expect(c.read(libraryProvider), hasLength(1));

    // Salin.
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
    await tester.tap(find.text('Salin prompt').first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(clip, contains('# Tugas\nRingkas artikel menjadi 3 paragraf'));
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Privasi hanya ditanya sekali', (tester) async {
    final fake = FakeProvider([_json(), _json()]);
    final c = await _start(tester, fake);
    await _submitIdea(tester, 'satu');
    await tester.tap(find.text('Lanjutkan'));
    await _settle(tester);

    c.read(routerProvider).go(Routes.create);
    await _settle(tester);
    await _submitIdea(tester, 'dua');
    expect(find.text('Sebelum mulai'), findsNothing);
    expect(fake.calls, hasLength(2));
  });

  testWidgets('Perhalus lalu Undo mengembalikan versi sebelumnya', (
    tester,
  ) async {
    final fake = FakeProvider([
      _json(),
      _json(task: 'Ringkas jadi 1 paragraf', constraints: 'Maks 50 kata'),
    ]);
    final c = await _start(tester, fake);
    await _submitIdea(tester, 'ringkas');
    await tester.tap(find.text('Lanjutkan'));
    await _settle(tester);

    final before = c.read(resultProvider).sections;
    await tester.tap(find.text('Lebih singkat'));
    await _settle(tester);

    final after = c.read(resultProvider);
    expect(after.sections.task, 'Ringkas jadi 1 paragraf');
    expect(after.sections.constraints, 'Maks 50 kata');
    expect(after.canUndo, isTrue);
    expect(fake.calls.last.system, contains('REVISI'));
    expect(fake.calls.last.user, contains('<prompt_saat_ini>'));
    expect(
      fake.calls.last.user,
      contains('Ringkas artikel menjadi 3 paragraf'),
    );

    c.read(resultProvider.notifier).undo();
    await tester.pump();
    expect(c.read(resultProvider).sections, before);
    c.read(resultProvider.notifier).redo();
    await tester.pump();
    expect(c.read(resultProvider).sections.task, 'Ringkas jadi 1 paragraf');
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('Error kuota tampil dengan opsi coba lagi dan Mode Manual', (
    tester,
  ) async {
    final fake = FakeProvider([
      const LlmException(GenErrorKind.quota),
      _json(),
    ]);
    final c = await _start(tester, fake);
    await _submitIdea(tester, 'ide');
    await tester.tap(find.text('Lanjutkan'));
    await _settle(tester);

    expect(c.read(resultProvider).status, GenStatus.error);
    expect(
      find.text('Kuota atau batas permintaan tercapai. Coba lagi nanti.'),
      findsOneWidget,
    );
    expect(find.text('Pakai Mode Manual'), findsOneWidget);
    // Ide tidak hilang.
    expect(c.read(resultProvider).record!.idea, 'ide');

    await tester.tap(find.text('Coba lagi'));
    await _settle(tester);
    expect(c.read(resultProvider).status, GenStatus.idle);
    expect(c.read(resultProvider).sections.role, 'Editor berita senior');
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets(
    'Respons bukan JSON: coba ulang sekali lalu fallback teks mentah',
    (tester) async {
      final fake = FakeProvider(['Maaf, ini bukan JSON.']);
      final c = await _start(tester, fake);
      await _submitIdea(tester, 'ide');
      await tester.tap(find.text('Lanjutkan'));
      await _settle(tester);

      expect(fake.calls, hasLength(2)); // satu kali coba ulang otomatis
      final s = c.read(resultProvider);
      expect(s.rawFallback, isTrue);
      expect(s.sections.task, 'Maaf, ini bukan JSON.');
      expect(
        find.textContaining('Respons tidak berformat standar'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets('Tanpa API key: dialog arahkan ke Pengaturan / Mode Manual', (
    tester,
  ) async {
    final c = await pumpApp(tester, size: const Size(1200, 2600));
    await _submitIdea(tester, 'ide');
    expect(find.text('API key belum diatur'), findsOneWidget);
    await tester.tap(find.text('Pakai Mode Manual'));
    await _settle(tester);
    expect(c.read(routerProvider).state.uri.path, Routes.manual);
  });

  testWidgets('Mode Template meminta variabel sebelum salin', (tester) async {
    final fake = FakeProvider([
      _json(task: 'Tulis email untuk {{penerima}} soal {{topik}}'),
    ]);
    final c = await _start(tester, fake);
    await tester.tap(find.text('Template').first);
    await tester.pump();
    await _submitIdea(tester, 'email');
    await tester.tap(find.text('Lanjutkan'));
    await _settle(tester);

    expect(fake.calls.single.user, contains('Mode: template'));
    expect(c.read(resultProvider).record!.isTemplate, isTrue);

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
    await tester.tap(find.text('Salin prompt').first);
    await _settle(tester);
    expect(find.text('Isi variabel'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'penerima'), 'Budi');
    await tester.enterText(find.widgetWithText(TextField, 'topik'), 'cuti');
    await tester.tap(find.text('Salin').last);
    await tester.pump(const Duration(milliseconds: 200));
    expect(clip, contains('Tulis email untuk Budi soal cuti'));
    await tester.pump(const Duration(seconds: 4));
  });
}

/// Menunggu pekerjaan async berantai (stream, dialog, simpan) selesai.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
