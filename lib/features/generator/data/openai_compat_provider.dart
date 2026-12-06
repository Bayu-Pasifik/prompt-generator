import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/llm_provider.dart';
import 'http_errors.dart';
import 'sse.dart';

/// Penyedia dengan endpoint kompatibel OpenAI (`/chat/completions`, SSE).
class OpenAiCompatProvider implements LlmProvider {
  OpenAiCompatProvider({
    required this.apiKey,
    required String baseUrl,
    http.Client Function()? clientFactory,
    this.idleTimeout = const Duration(seconds: 60),
  }) : baseUrl = baseUrl.replaceAll(RegExp(r'/+$'), ''),
       _clientFactory = clientFactory ?? http.Client.new;

  final String apiKey;
  final String baseUrl;
  final Duration idleTimeout;
  final http.Client Function() _clientFactory;

  Map<String, String> get _headers => {
    'authorization': 'Bearer $apiKey',
    'content-type': 'application/json',
  };

  @override
  Stream<String> generate({
    required String system,
    required String user,
    required String model,
    int maxTokens = 4096,
  }) async* {
    final client = _clientFactory();
    try {
      final req = http.Request('POST', Uri.parse('$baseUrl/chat/completions'))
        ..headers.addAll(_headers)
        ..body = jsonEncode({
          'model': model,
          'stream': true,
          'messages': [
            {'role': 'system', 'content': system},
            {'role': 'user', 'content': user},
          ],
        });
      final res = await client.send(req).timeout(idleTimeout);
      if (res.statusCode != 200) {
        throw mapHttpError(res.statusCode, await res.stream.bytesToString());
      }
      await for (final data in sseData(res.stream.timeout(idleTimeout))) {
        if (data.trim() == '[DONE]') break;
        final Object? json;
        try {
          json = jsonDecode(data);
        } catch (_) {
          continue;
        }
        if (json is! Map) continue;
        final choices = json['choices'];
        if (choices is List && choices.isNotEmpty) {
          final delta = (choices.first as Map?)?['delta'];
          final text = delta is Map ? delta['content'] : null;
          if (text is String && text.isNotEmpty) yield text;
        }
      }
    } catch (e) {
      throw mapNetworkError(e);
    } finally {
      client.close();
    }
  }

  @override
  Future<void> testConnection(String model) async {
    final client = _clientFactory();
    try {
      final res = await client
          .get(Uri.parse('$baseUrl/models'), headers: _headers)
          .timeout(idleTimeout);
      if (res.statusCode != 200) throw mapHttpError(res.statusCode, res.body);
    } catch (e) {
      throw mapNetworkError(e);
    } finally {
      client.close();
    }
  }
}
