import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prompt_generator/core/router/app_router.dart';
import 'package:prompt_generator/features/builder/domain/prompt_assembler.dart';
import 'package:prompt_generator/features/create/domain/prompt_type.dart';
import 'package:prompt_generator/features/generator/domain/quick_prompt_builder.dart';
import 'package:prompt_generator/features/result/providers.dart';

import 'helpers.dart';

void main() {
  const b = QuickPromptBuilder();

  group('QuickPromptBuilder', () {
    test('deteksi tipe dari kata kunci', () {
      expect(b.detect('Tuliskan email penawaran'), PromptType.writing);
      expect(b.detect('buat logo kedai kopi'), PromptType.image);
      expect(b.detect('fungsi python untuk hitung diskon'), PromptType.code);
      expect(b.detect('rencana belajar 3 bulan'), PromptType.planning);
      expect(b.detect('apa kabar'), PromptType.standard);
    });

    test('semua tipe menghasilkan enam bagian terisi', () {
      for (final t in PromptType.values) {
        final r = b.build(idea: 'ide uji', type: t);
        expect(r.sections.filledCount, 6, reason: t.name);
        expect(r.sections.task, startsWith('ide uji'));
        expect(r.type, isNot(PromptType.auto));
      }
    });

    test('template menyisipkan variabel; memori masuk ke konteks', () {
      final r = b.build(
        idea: '  ringkas   artikel  ',
        asTemplate: true,
        memories: ['Saya guru\nSD'],
      );
      expect(r.sections.context, contains('{{audiens}}'));
      expect(r.sections.format, contains('{{nada}}'));
      expect(r.sections.context, contains('- Saya guru SD'));
      expect(r.sections.task, startsWith('ringkas artikel'));
      expect(const PromptAssembler().assemble(r.sections), contains('Peran'));
    });
  });

  testWidgets('Tanpa key: pilih Mode Cepat di dialog -> Hasil terisi', (
    tester,
  ) async {
    final c = await pumpApp(tester, size: const Size(1200, 2600));
    await tester.enterText(
      find.byType(TextField).first,
      'tulis email ke dosen',
    );
    await tester.pump();
    await tester.tap(find.byTooltip('Buat').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pakai Mode Cepat'));
    await tester.pumpAndSettle();

    expect(c.read(routerProvider).state.uri.path, Routes.result);
    final r = c.read(resultProvider).record!;
    expect(r.type, PromptType.writing);
    expect(r.sections.filledCount, 6);
    expect(r.model, 'Mode Cepat');
  });
}
