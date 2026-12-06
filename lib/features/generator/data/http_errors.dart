import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../result/providers.dart' show GenErrorKind;
import '../domain/llm_provider.dart';

/// Memetakan status HTTP ke jenis kesalahan yang ramah pengguna.
LlmException mapHttpError(int status, String body) {
  final snippet = body.length > 300 ? body.substring(0, 300) : body;
  if (status == 401 || status == 403) {
    return LlmException(GenErrorKind.key, 'HTTP $status');
  }
  if (status == 402 || status == 429) {
    return LlmException(GenErrorKind.quota, 'HTTP $status');
  }
  if (status == 408 || status == 504) {
    return LlmException(GenErrorKind.timeout, 'HTTP $status');
  }
  return LlmException(GenErrorKind.generic, 'HTTP $status $snippet');
}

/// Menerjemahkan kesalahan jaringan umum menjadi [LlmException].
LlmException mapNetworkError(Object e) {
  if (e is LlmException) return e;
  if (e is TimeoutException) return const LlmException(GenErrorKind.timeout);
  if (e is SocketException ||
      e is http.ClientException ||
      e is HandshakeException) {
    return const LlmException(GenErrorKind.network);
  }
  return LlmException(GenErrorKind.generic, e.runtimeType.toString());
}
