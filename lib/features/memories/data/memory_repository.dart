import 'dart:io';

import '../../../core/storage/json_list_file.dart';

class Memory {
  final String id;
  final String text;
  final bool enabled;

  const Memory({required this.id, required this.text, this.enabled = true});

  Memory copyWith({String? text, bool? enabled}) =>
      Memory(id: id, text: text ?? this.text, enabled: enabled ?? this.enabled);

  Map<String, dynamic> toJson() => {'id': id, 'text': text, 'enabled': enabled};

  factory Memory.fromJson(Map<String, dynamic> j) => Memory(
    id: j['id'] as String,
    text: (j['text'] ?? '') as String,
    enabled: j['enabled'] != false,
  );
}

class MemoryRepository {
  MemoryRepository([File? file]) : _store = JsonListFile(file);

  final JsonListFile _store;
  final List<Memory> _items = [];

  Future<void> load() async {
    _items.clear();
    for (final j in await _store.read()) {
      try {
        _items.add(Memory.fromJson(j));
      } catch (_) {}
    }
  }

  List<Memory> get items => List.unmodifiable(_items);

  Future<void> upsert(Memory m) async {
    final i = _items.indexWhere((e) => e.id == m.id);
    if (i >= 0) {
      _items[i] = m;
    } else {
      _items.add(m);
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
