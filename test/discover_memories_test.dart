import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prompt_generator/core/router/app_router.dart';
import 'package:prompt_generator/features/create/domain/prompt_type.dart';
import 'package:prompt_generator/features/discover/presentation/search_page.dart';
import 'package:prompt_generator/features/discover/providers.dart';
import 'package:prompt_generator/features/discover/domain/discover_item.dart';
import 'package:prompt_generator/features/generator/domain/meta_prompt_builder.dart';
import 'package:prompt_generator/features/generator/generator_controller.dart';
import 'package:prompt_generator/features/generator/providers.dart';
import 'package:prompt_generator/features/library/data/prompt_repository.dart';
import 'package:prompt_generator/features/library/domain/prompt_record.dart';
import 'package:prompt_generator/features/builder/domain/prompt_sections.dart';
import 'package:prompt_generator/features/memories/providers.dart';
import 'package:prompt_generator/features/settings/data/settings_repository.dart';

import 'generate_flow_test.dart' show FakeProvider;
import 'helpers.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  group('discover.json', () {
    final raw = jsonDecode(
      File('assets/discover/discover.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final catalog = DiscoverCatalog.fromJson(raw);

    test('minimal 40 item dan semua item terbaca', () {
      expect((raw['items'] as List).length, catalog.items.length);
      expect(catalog.items.length, greaterThanOrEqualTo(40));
    });

    test('id unik, field wajib terisi, tipe valid', () {
      final ids = <String>{};
      for (final i in catalog.items) {
        expect(ids.add(i.id), isTrue, reason: 'id ganda: ${i.id}');
        expect(i.title.trim(), isNotEmpty, reason: i.id);
        expect(i.idea.trim().length, greaterThan(15), reason: i.id);
        expect(i.category.trim(), isNotEmpty, reason: i.id);
        expect(i.roles, isNotEmpty, reason: i.id);
      }
      for (final i in raw['items'] as List) {
        final t = (i as Map)['type'] as String;
        expect(
          PromptType.values.map((e) => e.id),
          contains(t),
          reason: i['id'] as String,
        );
      }
    });

    test('setiap peran yang dipakai terdaftar dan setiap peran punya item', () {
      final known = catalog.roles.map((r) => r.id).toSet();
      expect(known.length, 12);
      final used = <String>{};
      for (final i in catalog.items) {
        for (final r in i.roles) {
          expect(known, contains(r), reason: '${i.id} memakai peran $r');
          used.add(r);
        }
      }
      expect(used, known);
    });
  });

  testWidgets(
    'Discover: pilih peran memfilter; ketuk kartu mengisi ide dan tipe',
    (tester) async {
      final c = await pumpApp(tester, size: const Size(1200, 3000));
      await _loadCatalog(tester, c);
      expect(find.text('Discover'), findsWidgets);
      expect(find.text('Susun surat lamaran'), findsOneWidget);
      expect(find.text('Tinjau kode'), findsOneWidget);

      await tester.ensureVisible(
        find.widgetWithText(ChoiceChip, 'Engineering'),
      );
      await tester.tap(find.widgetWithText(ChoiceChip, 'Engineering'));
      await tester.pump();
      expect(find.text('Tinjau kode'), findsOneWidget);
      expect(find.text('Susun surat lamaran'), findsNothing);

      await tester.tap(find.text('Tinjau kode'));
      await tester.pump();
      final field = tester.widget<TextField>(find.byType(TextField).first);
      expect(field.controller!.text, contains('Tinjau potongan kode'));
      expect(find.text('Tipe: Code'), findsOneWidget);
    },
  );

  testWidgets('Discover: pencarian teks', (tester) async {
    final c = await pumpApp(tester, size: const Size(1200, 3000));
    await _loadCatalog(tester, c);
    // Kolom pencarian Discover adalah TextField kedua (setelah ide).
    await tester.enterText(find.byType(TextField).at(1), 'wawancara');
    await tester.pump();
    expect(find.text('Persiapan wawancara'), findsOneWidget);
    expect(find.text('Tinjau kode'), findsNothing);
  });

  testWidgets('Memories: tambah, nonaktifkan, hapus', (tester) async {
    final c = await pumpApp(tester, size: const Size(1200, 900));
    c.read(routerProvider).go(Routes.memories);
    await _settle(tester);
    expect(find.text('Belum ada memori.'), findsOneWidget);

    await tester.tap(find.text('Tambah memori').first);
    await _settle(tester);
    await tester.enterText(find.byType(TextField).last, 'Saya guru SMA');
    await tester.tap(find.text('Simpan'));
    await _settle(tester);
    expect(c.read(memoriesProvider).single.text, 'Saya guru SMA');
    expect(c.read(activeMemoryTextsProvider), ['Saya guru SMA']);

    await tester.tap(find.byType(Switch));
    await _settle(tester);
    expect(c.read(activeMemoryTextsProvider), isEmpty);

    await tester.tap(find.byTooltip('Hapus'));
    await _settle(tester);
    expect(c.read(memoriesProvider), isEmpty);
  });

  testWidgets(
    'Memori aktif ikut terkirim ke generator; bisa dimatikan per prompt',
    (tester) async {
      final fake = FakeProvider([
        '{"task":"T","detected_type":"standard"}',
        '{"task":"T","detected_type":"standard"}',
      ]);
      final store = MemorySecureKeyStore();
      await store.write('k');
      final c = await pumpApp(
        tester,
        size: const Size(1200, 3000),
        keyStore: store,
        extra: [
          llmBuilderProvider.overrideWithValue(() async => fake),
          metaPromptBuilderProvider.overrideWithValue(
            MetaPromptBuilder(loadAsset: (p) async => 'PANDUAN'),
          ),
        ],
      );
      await c.read(memoriesProvider.notifier).add('Saya guru SMA');
      await tester.pump();

      // Chip "Pakai memori (1)" muncul di layar Buat.
      expect(find.text('Pakai memori (1)'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'buat soal');
      await tester.pump();
      await tester.tap(find.byTooltip('Buat').first);
      await _settle(tester);
      await tester.tap(find.text('Lanjutkan'));
      await _settle(tester);
      expect(fake.calls.first.user, contains('- Saya guru SMA'));

      // Prompt kedua dengan memori dimatikan.
      c.read(routerProvider).go(Routes.create);
      await _settle(tester);
      await tester.tap(find.text('Pakai memori (1)'));
      await tester.pump();
      await tester.enterText(find.byType(TextField).first, 'buat soal lagi');
      await tester.pump();
      await tester.tap(find.byTooltip('Buat').first);
      await _settle(tester);
      expect(fake.calls.last.user, isNot(contains('Saya guru SMA')));
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets('Cari global: Library, Discover, Memories', (tester) async {
    final prompts = PromptRepository();
    final now = DateTime.now();
    await prompts.upsert(
      PromptRecord(
        id: 'a',
        title: 'Email cuti',
        sections: const PromptSections(task: 'Tulis email cuti tahunan'),
        createdAt: now,
        updatedAt: now,
      ),
    );
    final c = await pumpApp(
      tester,
      size: const Size(1200, 900),
      prompts: prompts,
    );
    await _loadCatalog(tester, c);
    await c.read(memoriesProvider.notifier).add('Saya suka email singkat');
    c.read(routerProvider).go(Routes.search);
    await _settle(tester);

    await tester.enterText(find.byType(TextField).first, 'email');
    await _settle(tester);
    expect(
      find.descendant(
        of: find.byType(SearchPage),
        matching: find.text('Email cuti'),
      ),
      findsOneWidget,
    ); // Library
    expect(find.text('Tulis email profesional'), findsOneWidget); // Discover
    expect(find.text('Saya suka email singkat'), findsOneWidget); // Memories

    await tester.enterText(find.byType(TextField).first, 'zzzzqqq');
    await _settle(tester);
    expect(find.text('Tidak ada hasil'), findsOneWidget);
  });
}

/// Katalog dimuat lewat I/O nyata; tunggu dulu sebelum menguji tampilannya.
Future<void> _loadCatalog(WidgetTester tester, dynamic container) async {
  await container.read(discoverCatalogProvider.future);
  await tester.pump();
}
