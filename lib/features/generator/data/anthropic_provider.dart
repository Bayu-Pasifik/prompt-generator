import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../result/providers.dart' show GenErrorKind;
import '../domain/llm_provider.dart';
import 'http_errors.dart';
import 'sse.dart';

/// Penyedia Anthropic lewat Messages API (`POST /v1/messages`, streaming SSE).
class AnthropicProvider implements LlmProvider {
  AnthropicProvider({
    required this.apiKey,
    this.baseUrl = 'https://api.anthropic.com',
    http.Client Function()? clientFactory,
    this.idleTimeout = const Duration(seconds: 60),
  }) : _clientFactory = clientFactory ?? http.Client.new;

  static const apiVersion = '2023-06-01';

  final String apiKey;
  final String baseUrl;
  final Duration idleTimeout;
  final http.Client Function() _clientFactory;

  http.Request _request(Map<String, dynamic> body) {
    return http.Request('POST', Uri.parse('$baseUrl/v1/messages'))
      ..headers.addAll({
        'x-api-key': apiKey,
        'anthropic-version': apiVersion,
        'content-type': 'application/json',
      })
      ..body = jsonEncode(body);
  }

  @override
  Stream<String> generate({
    required String system,
    required String user,
    required String model,
    int maxTokens = 4096,
  }) async* {
    final client = _clientFactory();
    try {
      final res = await client
          .send(
            _request({
              'model': model,
              'max_tokens': maxTokens,
              'stream': true,
              'system': system,
              'messages': [
                {'role': 'user', 'content': user},
              ],
            }),
          )
          .timeout(idleTimeout);
      if (res.statusCode != 200) {
        throw mapHttpError(res.statusCode, await res.stream.bytesToString());
      }
      await for (final data in sseData(res.stream.timeout(idleTimeout))) {
        final Object? json;
        try {
          json = jsonDecode(data);
        } catch (_) {
          continue;
        }
        if (json is! Map) continue;
        final type = json['type'];
        if (type == 'content_block_delta') {
          final delta = json['delta'];
          if (delta is Map && delta['type'] == 'text_delta') {
            final text = delta['text'];
            if (text is String && text.isNotEmpty) yield text;
          }
        } else if (type == 'error') {
          final err = json['error'];
          final etype = err is Map ? err['type'] : null;
          throw LlmException(
            etype == 'rate_limit_error' || etype == 'overloaded_error'
                ? GenErrorKind.quota
                : GenErrorKind.generic,
            etype?.toString(),
          );
        } else if (type == 'message_stop') {
          break;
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
          .send(
            _request({
              'model': model,
              'max_tokens': 8,
              'messages': [
                {'role': 'user', 'content': 'ping'},
              ],
            }),
          )
          .timeout(idleTimeout);
      final body = await res.stream.bytesToString();
      if (res.statusCode != 200) throw mapHttpError(res.statusCode, body);
    } catch (e) {
      throw mapNetworkError(e);
    } finally {
      client.close();
    }
  }
}
