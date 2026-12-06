import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/json_list_file.dart';
import '../builder/domain/prompt_assembler.dart';
import '../builder/domain/prompt_sections.dart';
import '../create/domain/prompt_type.dart';
import '../library/domain/prompt_record.dart';
import '../library/providers.dart';

enum GenStatus { idle, streaming, error }

enum GenErrorKind { network, key, quota, timeout, invalid, generic }

class ResultState {
  final PromptRecord? record;
  final List<PromptSections> undoStack;
  final List<PromptSections> redoStack;
  final GenStatus status;
  final GenErrorKind? error;

  /// Teks mentah bila respons tidak bisa diparse.
  final bool rawFallback;

  const ResultState({
    this.record,
    this.undoStack = const [],
    this.redoStack = const [],
    this.status = GenStatus.idle,
    this.error,
    this.rawFallback = false,
  });

  PromptSections get sections => record?.sections ?? PromptSections.empty;
  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;

  ResultState copyWith({
    PromptRecord? record,
    List<PromptSections>? undoStack,
    List<PromptSections>? redoStack,
    GenStatus? status,
    GenErrorKind? error,
    bool clearError = false,
    bool? rawFallback,
  }) => ResultState(
    record: record ?? this.record,
    undoStack: undoStack ?? this.undoStack,
    redoStack: redoStack ?? this.redoStack,
    status: status ?? this.status,
    error: clearError ? null : (error ?? this.error),
    rawFallback: rawFallback ?? this.rawFallback,
  );
}

/// Prompt yang sedang dikerjakan (hasil generate, Mode Manual, atau dibuka
/// dari Library). Perubahan disimpan otomatis ke Library.
class ResultController extends Notifier<ResultState> {
  Timer? _timer;
  static const _assembler = PromptAssembler();

  @override
  ResultState build() {
    ref.onDispose(() => _timer?.cancel());
    return const ResultState();
  }

  PromptRecord _blank({
    String idea = '',
    PromptType type = PromptType.standard,
    bool isTemplate = false,
    PromptSections sections = PromptSections.empty,
    String title = '',
    String? model,
  }) {
    final now = DateTime.now();
    return PromptRecord(
      id: newId(),
      title: title,
      idea: idea,
      type: type,
      isTemplate: isTemplate,
      sections: sections,
      model: model,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Mulai prompt kosong (Mode Manual atau awal generate).
  void startBlank({
    String idea = '',
    PromptType type = PromptType.standard,
    bool isTemplate = false,
  }) {
    _timer?.cancel();
    state = ResultState(
      record: _blank(idea: idea, type: type, isTemplate: isTemplate),
    );
  }

  void open(PromptRecord r) {
    _timer?.cancel();
    state = ResultState(record: r);
  }

  void setStatus(GenStatus status, {GenErrorKind? error}) {
    state = state.copyWith(
      status: status,
      error: error,
      clearError: error == null,
    );
  }

  void editSection(SectionKey key, String value) {
    final r = state.record;
    if (r == null) return;
    final oldTask = r.sections.task;
    var next = r.copyWith(sections: r.sections.set(key, value));
    if (key == SectionKey.task &&
        (r.title.isEmpty || r.title == autoTitle(oldTask))) {
      next = next.copyWith(title: autoTitle(value));
    }
    state = state.copyWith(record: next, rawFallback: false);
    _scheduleSave();
  }

  void setTitle(String title) {
    final r = state.record;
    if (r == null) return;
    state = state.copyWith(record: r.copyWith(title: title));
    _scheduleSave();
  }

  /// Pembaruan sementara saat streaming: tanpa undo dan tanpa simpan.
  void applyStreaming(PromptSections s, {String? title}) {
    final r = state.record;
    if (r == null) return;
    var next = r.copyWith(sections: s);
    if (title != null && title.isNotEmpty) next = next.copyWith(title: title);
    state = state.copyWith(record: next);
  }

  void setMeta({PromptType? type, String? model}) {
    final r = state.record;
    if (r == null) return;
    state = state.copyWith(
      record: r.copyWith(type: type, model: model),
    );
    _scheduleSave();
  }

  /// Mengganti seluruh bagian (hasil generate / perhalus).
  /// [pushUndo] menyimpan keadaan sebelumnya agar bisa diurungkan.
  void replaceSections(
    PromptSections s, {
    String? title,
    bool pushUndo = true,
    bool rawFallback = false,
  }) {
    final r = state.record;
    if (r == null) return;
    final undo = pushUndo && !r.sections.isEmpty
        ? [...state.undoStack, r.sections]
        : state.undoStack;
    var next = r.copyWith(sections: s);
    final newTitle = title?.trim();
    if (newTitle != null && newTitle.isNotEmpty) {
      next = next.copyWith(title: newTitle);
    } else if (next.title.isEmpty) {
      next = next.copyWith(title: autoTitle(s.task));
    }
    state = state.copyWith(
      record: next,
      undoStack: undo,
      redoStack: const [],
      rawFallback: rawFallback,
    );
    _scheduleSave(immediate: true);
  }

  void undo() {
    final r = state.record;
    if (r == null || !state.canUndo) return;
    final prev = state.undoStack.last;
    state = state.copyWith(
      record: r.copyWith(sections: prev),
      undoStack: state.undoStack.sublist(0, state.undoStack.length - 1),
      redoStack: [...state.redoStack, r.sections],
    );
    _scheduleSave();
  }

  void redo() {
    final r = state.record;
    if (r == null || !state.canRedo) return;
    final next = state.redoStack.last;
    state = state.copyWith(
      record: r.copyWith(sections: next),
      redoStack: state.redoStack.sublist(0, state.redoStack.length - 1),
      undoStack: [...state.undoStack, r.sections],
    );
    _scheduleSave();
  }

  Future<void> toggleFavorite() async {
    final r = state.record;
    if (r == null) return;
    state = state.copyWith(record: r.copyWith(isFavorite: !r.isFavorite));
    await flush();
  }

  /// Teks prompt final dalam Markdown.
  String get promptText => _assembler.assemble(state.sections);

  void _scheduleSave({bool immediate = false}) {
    _timer?.cancel();
    if (immediate) {
      unawaited(flush());
    } else {
      _timer = Timer(
        const Duration(milliseconds: 700),
        () => unawaited(flush()),
      );
    }
  }

  /// Simpan sekarang. Prompt kosong yang belum pernah disimpan dilewati.
  Future<void> flush() async {
    _timer?.cancel();
    final r = state.record;
    if (r == null) return;
    final exists = ref.read(libraryProvider).any((e) => e.id == r.id);
    if (r.sections.isEmpty && !exists) return;
    final saved = r.copyWith(updatedAt: DateTime.now());
    state = state.copyWith(record: saved);
    await ref.read(libraryProvider.notifier).upsert(saved);
  }
}

final resultProvider = NotifierProvider<ResultController, ResultState>(
  ResultController.new,
);

/// Teks prompt final yang selalu mengikuti state.
final promptTextProvider = Provider<String>((ref) {
  final s = ref.watch(resultProvider).sections;
  return const PromptAssembler().assemble(s);
});
