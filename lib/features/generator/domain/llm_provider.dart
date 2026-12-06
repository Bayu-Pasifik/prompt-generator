import '../../result/providers.dart' show GenErrorKind;

/// Kesalahan dari penyedia LLM. [detail] hanya untuk debugging internal dan
/// tidak pernah menyertakan API key.
class LlmException implements Exception {
  const LlmException(this.kind, [this.detail]);

  final GenErrorKind kind;
  final String? detail;

  @override
  String toString() =>
      'LlmException($kind${detail == null ? '' : ': $detail'})';
}

/// Antarmuka penyedia LLM. Implementasi baru cukup memenuhi dua metode ini.
abstract class LlmProvider {
  /// Mengalirkan potongan teks hasil. Membatalkan langganan stream
  /// membatalkan permintaan jaringan.
  Stream<String> generate({
    required String system,
    required String user,
    required String model,
    int maxTokens = 4096,
  });

  /// Melempar [LlmException] bila koneksi atau key bermasalah.
  Future<void> testConnection(String model);
}
