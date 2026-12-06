import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/json_list_file.dart';
import 'data/memory_repository.dart';

final memoryRepositoryProvider = Provider<MemoryRepository>(
  (ref) =>
      throw UnimplementedError('memoryRepositoryProvider belum di-override'),
);

class MemoriesNotifier extends Notifier<List<Memory>> {
  @override
  List<Memory> build() => ref.watch(memoryRepositoryProvider).items;

  MemoryRepository get _repo => ref.read(memoryRepositoryProvider);

  Future<void> add(String text) async {
    final t = text.trim();
    if (t.isEmpty) return;
    await _repo.upsert(Memory(id: newId(), text: t));
    state = _repo.items;
  }

  Future<void> update(Memory m) async {
    await _repo.upsert(m);
    state = _repo.items;
  }

  Future<void> remove(String id) async {
    await _repo.remove(id);
    state = _repo.items;
  }

  Future<void> clearAll() async {
    await _repo.clear();
    state = _repo.items;
  }
}

final memoriesProvider = NotifierProvider<MemoriesNotifier, List<Memory>>(
  MemoriesNotifier.new,
);

/// Teks memori yang aktif, siap dikirim ke generator.
final activeMemoryTextsProvider = Provider<List<String>>((ref) {
  return ref
      .watch(memoriesProvider)
      .where((m) => m.enabled && m.text.trim().isNotEmpty)
      .map((m) => m.text.trim())
      .toList();
});
