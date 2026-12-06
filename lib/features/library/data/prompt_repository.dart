import 'dart:io';

import '../../../core/storage/json_list_file.dart';
import '../domain/prompt_record.dart';

/// Penyimpanan Library. Memuat sekali ke memori; setiap perubahan ditulis
/// kembali ke berkas JSON.
class PromptRepository {
  PromptRepository([File? file]) : _store = JsonListFile(file);

  final JsonListFile _store;
  final List<PromptRecord> _items = [];

  Future<void> load() async {
    _items.clear();
    for (final j in await _store.read()) {
      try {
        _items.add(PromptRecord.fromJson(j));
      } catch (_) {
        // lewati entri rusak
      }
    }
  }

  /// Terbaru lebih dulu.
  List<PromptRecord> get items {
    final copy = [..._items];
    copy.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return copy;
  }

  PromptRecord? byId(String id) {
    for (final r in _items) {
      if (r.id == id) return r;
    }
    return null;
  }

  Future<void> upsert(PromptRecord r) async {
    final i = _items.indexWhere((e) => e.id == r.id);
    if (i >= 0) {
      _items[i] = r;
    } else {
      _items.add(r);
    }
    await _persist();
  }

  Future<void> remove(String id) async {
    _items.removeWhere((e) => e.id == id);
    await _persist();
  }

  Future<void> clear() async {
    _items.clear();
    await _persist();
  }

  Future<void> _persist() =>
      _store.write(_items.map((e) => e.toJson()).toList());
}
