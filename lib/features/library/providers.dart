import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/json_list_file.dart';
import 'data/prompt_repository.dart';
import 'domain/prompt_record.dart';

/// Di-override di main() setelah repository dimuat.
final promptRepositoryProvider = Provider<PromptRepository>(
  (ref) =>
      throw UnimplementedError('promptRepositoryProvider belum di-override'),
);

class LibraryNotifier extends Notifier<List<PromptRecord>> {
  @override
  List<PromptRecord> build() => ref.watch(promptRepositoryProvider).items;

  PromptRepository get _repo => ref.read(promptRepositoryProvider);

  Future<void> upsert(PromptRecord r) async {
    await _repo.upsert(r);
    state = _repo.items;
  }

  Future<void> remove(String id) async {
    await _repo.remove(id);
    state = _repo.items;
  }

  Future<void> toggleFavorite(String id) async {
    final r = _repo.byId(id);
    if (r == null) return;
    await _repo.upsert(r.copyWith(isFavorite: !r.isFavorite));
    state = _repo.items;
  }

  Future<PromptRecord> duplicate(String id) async {
    final r = _repo.byId(id)!;
    final now = DateTime.now();
    final copy = PromptRecord(
      id: newId(),
      title: '${r.title} (salinan)',
      idea: r.idea,
      type: r.type,
      isTemplate: r.isTemplate,
      sections: r.sections,
      model: r.model,
      createdAt: now,
      updatedAt: now,
    );
    await upsert(copy);
    return copy;
  }

  /// Salin prompt sebagai template baru (variabel `{{...}}` dipakai saat salin).
  Future<void> saveAsTemplate(String id) async {
    final r = _repo.byId(id);
    if (r == null) return;
    final now = DateTime.now();
    await upsert(
      PromptRecord(
        id: newId(),
        title: r.title,
        idea: r.idea,
        type: r.type,
        isTemplate: true,
        sections: r.sections,
        model: r.model,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<void> clearAll() async {
    await _repo.clear();
    state = _repo.items;
  }
}

final libraryProvider = NotifierProvider<LibraryNotifier, List<PromptRecord>>(
  LibraryNotifier.new,
);
