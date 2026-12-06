import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

enum ExportFormat { md, txt }

/// Menyalin, mengekspor, dan membagikan teks prompt.
class ExportService {
  const ExportService();

  Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  /// Nama berkas aman untuk Windows dan Android.
  static String safeFileName(String title, {String fallback = 'prompt'}) {
    var s = title
        .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    s = s.replaceAll(RegExp(r'[. ]+$'), '');
    if (s.length > 60) s = s.substring(0, 60).trim();
    if (s.isEmpty) return fallback;
    const reserved = {
      'con',
      'prn',
      'aux',
      'nul',
      'com1',
      'com2',
      'com3',
      'lpt1',
      'lpt2',
      'lpt3',
    };
    if (reserved.contains(s.toLowerCase())) return '${s}_';
    return s;
  }

  static bool get _isDesktop =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  /// Menyimpan ke berkas. Desktop: dialog "Simpan sebagai". Android: ke
  /// folder dokumen aplikasi. Mengembalikan jalur, atau null bila dibatalkan.
  Future<String?> saveFile(
    String text, {
    required String title,
    required ExportFormat format,
  }) async {
    final ext = format.name;
    final name = '${safeFileName(title)}.$ext';
    if (_isDesktop) {
      final location = await getSaveLocation(
        suggestedName: name,
        acceptedTypeGroups: [
          XTypeGroup(label: ext, extensions: [ext]),
        ],
      );
      if (location == null) return null;
      var path = location.path;
      if (!path.toLowerCase().endsWith('.$ext')) path = '$path.$ext';
      await File(path).writeAsString(text, flush: true);
      return path;
    }
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}$name');
    await file.writeAsString(text, flush: true);
    return file.path;
  }

  Future<void> share(String text, {String? title}) async {
    await SharePlus.instance.share(ShareParams(text: text, title: title));
  }
}
