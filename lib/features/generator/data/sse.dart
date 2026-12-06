import 'dart:convert';

/// Mengubah stream byte SSE menjadi isi baris `data:` per event.
/// Event dipisah baris kosong; beberapa baris `data:` digabung dengan `\n`.
Stream<String> sseData(Stream<List<int>> bytes) async* {
  final buffer = <String>[];
  await for (final line
      in bytes.transform(utf8.decoder).transform(const LineSplitter())) {
    if (line.isEmpty) {
      if (buffer.isNotEmpty) {
        yield buffer.join('\n');
        buffer.clear();
      }
      continue;
    }
    if (line.startsWith(':')) continue; // komentar / keep-alive
    if (line.startsWith('data:')) {
      var v = line.substring(5);
      if (v.startsWith(' ')) v = v.substring(1);
      buffer.add(v);
    }
  }
  if (buffer.isNotEmpty) yield buffer.join('\n');
}
