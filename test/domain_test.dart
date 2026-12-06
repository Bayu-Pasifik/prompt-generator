import 'package:flutter_test/flutter_test.dart';
import 'package:prompt_generator/features/builder/domain/prompt_assembler.dart';
import 'package:prompt_generator/features/builder/domain/prompt_sections.dart';
import 'package:prompt_generator/features/builder/domain/variable_parser.dart';

void main() {
  const assembler = PromptAssembler();
  const parser = VariableParser();

  group('PromptAssembler', () {
    test('semua kosong menghasilkan string kosong', () {
      expect(assembler.assemble(PromptSections.empty), '');
      expect(PromptSections.empty.isEmpty, isTrue);
    });

    test('hanya Tugas terisi menghasilkan satu bagian', () {
      final out = assembler.assemble(const PromptSections(task: 'Ringkas'));
      expect(out, '# Tugas\nRingkas');
    });

    test('semua terisi mengikuti urutan tetap', () {
      final out = assembler.assemble(
        const PromptSections(
          constraints: 'f',
          examples: 'e',
          format: 'd',
          task: 'c',
          context: 'b',
          role: 'a',
        ),
      );
      expect(
        out,
        '# Peran\na\n\n# Konteks\nb\n\n# Tugas\nc\n\n# Format Output\nd\n\n# Contoh\ne\n\n# Batasan\nf',
      );
    });

    test('spasi berlebih dipangkas dan bagian spasi-saja dilewati', () {
      final out = assembler.assemble(
        const PromptSections(role: '  Editor  \n', context: '   ', task: 'X'),
      );
      expect(out, '# Peran\nEditor\n\n# Tugas\nX');
    });

    test('karakter khusus dan emoji dipertahankan', () {
      final out = assembler.assemble(
        const PromptSections(task: 'Tulis "halo" & <tag> 😀 # bukan judul'),
      );
      expect(out, '# Tugas\nTulis "halo" & <tag> 😀 # bukan judul');
    });
  });

  group('PromptSections', () {
    test('toJson/fromJson bolak-balik', () {
      const s = PromptSections(role: 'a', task: 'b', constraints: 'c');
      expect(PromptSections.fromJson(s.toJson()), s);
    });

    test('fromJson menoleransi field hilang dan null', () {
      final s = PromptSections.fromJson({'role': 'a', 'task': null});
      expect(s.role, 'a');
      expect(s.task, '');
      expect(s.filledCount, 1);
    });
  });

  group('VariableParser', () {
    test('mengekstrak nama unik dan memangkas spasi', () {
      const s = PromptSections(
        role: 'Kamu {{ peran }}',
        task: 'Tulis untuk {{audiens}} dan {{audiens}} soal {{topik}}',
      );
      expect(parser.extract(s), {'peran', 'audiens', 'topik'});
    });

    test('tanpa variabel menghasilkan himpunan kosong', () {
      expect(parser.extract(const PromptSections(task: 'biasa')), isEmpty);
    });

    test('apply mengganti nilai yang diberikan, sisanya tetap utuh', () {
      const s = PromptSections(task: 'Halo {{nama}}, topik {{topik}}');
      final out = parser.apply(s, {'nama': 'Budi', 'topik': ''});
      expect(out.task, 'Halo Budi, topik {{topik}}');
    });
  });
}
