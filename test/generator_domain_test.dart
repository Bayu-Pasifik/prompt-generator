import 'package:flutter_test/flutter_test.dart';
import 'package:prompt_generator/features/builder/domain/prompt_sections.dart';
import 'package:prompt_generator/features/create/domain/prompt_type.dart';
import 'package:prompt_generator/features/generator/domain/meta_prompt_builder.dart';
import 'package:prompt_generator/features/generator/domain/response_parser.dart';

void main() {
  const parser = ResponseParser();

  group('ResponseParser.parse', () {
    test('JSON valid', () {
      final p = parser.parse(
        '{"title":"Judul","detected_type":"writing","role":"R","context":"C",'
        '"task":"T","format":"F","examples":"","constraints":"B"}',
      );
      expect(p.title, 'Judul');
      expect(p.detectedType, PromptType.writing);
      expect(p.sections.role, 'R');
      expect(p.sections.examples, '');
      expect(p.sections.constraints, 'B');
    });

    test('toleran code fence dan teks di sekitar', () {
      final p = parser.parse(
        'Tentu!\n```json\n{"task":"Tulis {kurung} \\"kutip\\"","role":"R"}\n```\nSelesai',
      );
      expect(p.sections.task, 'Tulis {kurung} "kutip"');
      expect(p.sections.role, 'R');
    });

    test('field hilang menjadi kosong; list digabung baris', () {
      final p = parser.parse('{"task":"T","constraints":["a","b"]}');
      expect(p.sections.context, '');
      expect(p.sections.constraints, 'a\nb');
    });

    test('detected_type tak dikenal atau auto diabaikan', () {
      expect(
        parser.parse('{"task":"T","detected_type":"auto"}').detectedType,
        isNull,
      );
      expect(
        parser.parse('{"task":"T","detected_type":"xyz"}').detectedType,
        isNull,
      );
    });

    test('gagal: kosong, bukan JSON, JSON terpotong, semua bagian kosong', () {
      expect(() => parser.parse(''), throwsFormatException);
      expect(() => parser.parse('halo dunia'), throwsFormatException);
      expect(() => parser.parse('{"task":"T"'), throwsFormatException);
      expect(
        () => parser.parse('{"title":"x","task":"  "}'),
        throwsFormatException,
      );
      expect(() => parser.parse('[1,2]'), throwsFormatException);
    });
  });

  group('ResponseParser.partial', () {
    test('mengisi bagian yang sudah lengkap dan sebagian', () {
      final p = parser.partial(
        '{"title":"Hai","role":"Editor","task":"Ringkas\\nartik',
      );
      expect(p.title, 'Hai');
      expect(p.sections.role, 'Editor');
      expect(p.sections.task, 'Ringkas\nartik');
      expect(p.sections.context, '');
    });

    test('escape terpotong dan unicode', () {
      expect(parser.partial('{"task":"a\\').sections.task, 'a');
      expect(parser.partial('{"task":"\\u00e9x').sections.task, 'éx');
      expect(parser.partial('{"task":"a\\u00').sections.task, 'a');
    });

    test('berfungsi dengan fence terbuka', () {
      final p = parser.partial('```json\n{"role":"R"');
      expect(p.sections.role, 'R');
    });
  });

  group('MetaPromptBuilder', () {
    Future<String> fakeLoad(String path) async => 'PANDUAN($path)';

    test(
      'generasi: ide dalam penanda data, memori disertakan, mode benar',
      () async {
        final b = MetaPromptBuilder(loadAsset: fakeLoad);
        final g = await b.forGeneration(
          idea: ' tulis email ',
          type: PromptType.writing,
          asTemplate: false,
          memories: ['Saya guru', 'Suka\nringkas'],
        );
        expect(g.system, contains('PANDUAN(assets/meta_prompts/writing.md)'));
        expect(g.system, isNot(contains('Mode TEMPLATE')));
        expect(g.user, contains('Mode: prompt'));
        expect(
          g.user,
          contains('<ide_pengguna>\ntulis email\n</ide_pengguna>'),
        );
        expect(g.user, contains('- Saya guru'));
        expect(g.user, contains('- Suka ringkas'));
      },
    );

    test('template menambah aturan variabel', () async {
      final b = MetaPromptBuilder(loadAsset: fakeLoad);
      final g = await b.forGeneration(
        idea: 'x',
        type: PromptType.auto,
        asTemplate: true,
      );
      expect(g.system, contains('Mode TEMPLATE'));
      expect(g.user, contains('Mode: template'));
      expect(g.user, isNot(contains('<memori_pengguna>')));
    });

    test('aset gagal dimuat tidak membuat crash', () async {
      final b = MetaPromptBuilder(loadAsset: (_) async => throw Exception('x'));
      final g = await b.forGeneration(
        idea: 'x',
        type: PromptType.code,
        asTemplate: false,
      );
      expect(g.system, isNot(contains('Panduan tipe')));
    });

    test('revisi memuat prompt saat ini sebagai JSON dan instruksi', () async {
      final b = MetaPromptBuilder(loadAsset: fakeLoad);
      final g = await b.forRefinement(
        current: const PromptSections(task: 'T'),
        instruction: 'lebih singkat',
        type: PromptType.standard,
        asTemplate: false,
      );
      expect(g.system, contains('REVISI'));
      expect(g.user, contains('<prompt_saat_ini>'));
      expect(g.user, contains('"task":"T"'));
      expect(
        g.user,
        contains('<instruksi_revisi>\nlebih singkat\n</instruksi_revisi>'),
      );
    });
  });
}
