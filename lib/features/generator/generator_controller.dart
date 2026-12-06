import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../builder/domain/prompt_sections.dart';
import '../create/domain/prompt_type.dart';
import '../memories/providers.dart';
import '../result/providers.dart';
import '../settings/providers.dart';
import 'domain/llm_provider.dart';
import 'domain/meta_prompt_builder.dart';
import 'domain/response_parser.dart';
import 'providers.dart';

final metaPromptBuilderProvider = Provider<MetaPromptBuilder>(
  (ref) => MetaPromptBuilder(),
);

class _Request {
  const _Request({
    required this.idea,
    required this.type,
    required this.asTemplate,
    required this.useMemories,
  });

  final String idea;
  final PromptType type;
  final bool asTemplate;
  final bool useMemories;
}

/// Menjalankan generate dan perhalus, lalu menulis hasilnya ke
/// [ResultController]. Status dan error ada di [ResultState].
class GeneratorController {
  GeneratorController(this._ref);

  final Ref _ref;
  static const _parser = ResponseParser();

  StreamSubscription<String>? _sub;
  Completer<void>? _done;
  bool _cancelled = false;
  int _token = 0;
  _Request? _last;

  bool get busy => _sub != null;

  ResultController get _result => _ref.read(resultProvider.notifier);

  /// Mulai prompt baru dari ide.
  Future<void> generate({
    required String idea,
    required PromptType type,
    required bool asTemplate,
    required bool useMemories,
  }) async {
    if (busy) return;
    _last = _Request(
      idea: idea,
      type: type,
      asTemplate: asTemplate,
      useMemories: useMemories,
    );
    _result.startBlank(idea: idea, type: type, isTemplate: asTemplate);
    _result.setMeta(model: _ref.read(settingsProvider).model);
    await _runGeneration(_last!);
  }

  /// Ulangi generate terakhir (setelah error).
  Future<void> retry() async {
    final r = _last;
    if (r == null || busy) return;
    _result.applyStreaming(PromptSections.empty);
    await _runGeneration(r);
  }

  /// Revisi prompt saat ini sesuai instruksi.
  Future<void> refine(String instruction) async {
    final text = instruction.trim();
    final state = _ref.read(resultProvider);
    final record = state.record;
    if (text.isEmpty || busy || record == null) return;
    final before = record.sections;
    final memories = (_last?.useMemories ?? true)
        ? _ref.read(activeMemoryTextsProvider)
        : const <String>[];
    final prompt = await _ref
        .read(metaPromptBuilderProvider)
        .forRefinement(
          current: before,
          instruction: text,
          type: record.type,
          asTemplate: record.isTemplate,
          memories: memories,
        );
    await _stream(prompt, before: before, isRefine: true, autoType: false);
  }

  /// [silent] = abaikan hasil tanpa merapikan state (dipakai saat prompt
  /// lain menggantikan yang sedang berjalan).
  void cancel({bool silent = false}) {
    if (silent) _token++;
    if (!busy) return;
    _cancelled = true;
    final sub = _sub;
    _sub = null;
    sub?.cancel();
    final d = _done;
    if (d != null && !d.isCompleted) d.complete();
  }

  Future<void> _runGeneration(_Request r) async {
    final memories = r.useMemories
        ? _ref.read(activeMemoryTextsProvider)
        : const <String>[];
    final prompt = await _ref
        .read(metaPromptBuilderProvider)
        .forGeneration(
          idea: r.idea,
          type: r.type,
          asTemplate: r.asTemplate,
          memories: memories,
        );
    await _stream(
      prompt,
      before: PromptSections.empty,
      isRefine: false,
      autoType: r.type == PromptType.auto,
    );
  }

  Future<void> _consume(Stream<String> s, void Function(String) onChunk) {
    final c = Completer<void>();
    _done = c;
    _sub = s.listen(
      onChunk,
      onError: (Object e, StackTrace st) {
        if (!c.isCompleted) c.completeError(e, st);
      },
      onDone: () {
        if (!c.isCompleted) c.complete();
      },
      cancelOnError: true,
    );
    return c.future;
  }

  Future<void> _stream(
    GenerationPrompt prompt, {
    required PromptSections before,
    required bool isRefine,
    required bool autoType,
  }) async {
    final result = _result;
    final provider = await _ref.read(llmBuilderProvider)();
    if (provider == null) {
      result.setStatus(GenStatus.error, error: GenErrorKind.key);
      return;
    }
    final model = _ref.read(settingsProvider).model;
    _cancelled = false;
    final token = ++_token;

    for (var attempt = 0; attempt < 2; attempt++) {
      result.setStatus(GenStatus.streaming);
      final buffer = StringBuffer();
      try {
        await _consume(
          provider.generate(
            system: prompt.system,
            user: prompt.user,
            model: model,
          ),
          (chunk) {
            buffer.write(chunk);
            final part = _parser.partial(buffer.toString());
            result.applyStreaming(
              part.sections,
              title: isRefine ? null : part.title,
            );
          },
        );
      } on LlmException catch (e) {
        if (token != _token) return;
        _sub = null;
        if (isRefine) result.applyStreaming(before);
        result.setStatus(GenStatus.error, error: e.kind);
        await result.flush();
        return;
      } catch (_) {
        if (token != _token) return;
        _sub = null;
        if (isRefine) result.applyStreaming(before);
        result.setStatus(GenStatus.error, error: GenErrorKind.generic);
        return;
      }
      if (token != _token) return;
      _sub = null;

      if (_cancelled) {
        if (isRefine) result.applyStreaming(before);
        result.setStatus(GenStatus.idle);
        await result.flush();
        return;
      }

      try {
        final parsed = _parser.parse(buffer.toString());
        if (isRefine) result.applyStreaming(before);
        result.replaceSections(
          parsed.sections,
          title: isRefine ? null : parsed.title,
          pushUndo: isRefine,
        );
        if (autoType) {
          result.setMeta(type: parsed.detectedType ?? PromptType.standard);
        }
        result.setStatus(GenStatus.idle);
        return;
      } on FormatException {
        if (isRefine) result.applyStreaming(before);
        if (attempt == 1) {
          final raw = buffer.toString().trim();
          if (isRefine || raw.isEmpty) {
            result.setStatus(GenStatus.error, error: GenErrorKind.invalid);
            return;
          }
          result.replaceSections(
            PromptSections(task: raw),
            pushUndo: false,
            rawFallback: true,
          );
          if (autoType) result.setMeta(type: PromptType.standard);
          result.setStatus(GenStatus.idle);
          return;
        }
        if (!isRefine) result.applyStreaming(PromptSections.empty);
      }
    }
  }
}

final generatorProvider = Provider<GeneratorController>((ref) {
  final c = GeneratorController(ref);
  ref.onDispose(c.cancel);
  return c;
});
