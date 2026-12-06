import 'dart:convert';
import 'dart:io';

/// Penyimpanan daftar JSON di satu berkas. Bila [file] null, data hanya
/// di memori (dipakai untuk pengujian).
class JsonListFile {
  JsonListFile(this.file);

  final File? file;

  Future<List<Map<String, dynamic>>> read() async {
    final f = file;
    if (f == null || !await f.exists()) return [];
    try {
      final raw = await f.readAsString();
      if (raw.trim().isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      // Berkas rusak: jangan crash. Simpan salinan lalu mulai kosong.
      try {
        await f.rename('${f.path}.corrupt');
      } catch (_) {}
      return [];
    }
  }

  Future<void> write(List<Map<String, dynamic>> items) async {
    final f = file;
    if (f == null) return;
    await f.parent.create(recursive: true);
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(jsonEncode(items), flush: true);
    if (await f.exists()) await f.delete();
    await tmp.rename(f.path);
  }
}

/// ID unik sederhana berbasis waktu.
String newId() {
  final now = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  final rnd = (DateTime.now().microsecond * 7919 % 46656).toRadixString(36);
  return '$now$rnd';
}
