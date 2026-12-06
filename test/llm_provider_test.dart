import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prompt_generator/features/generator/data/anthropic_provider.dart';
import 'package:prompt_generator/features/generator/data/openai_compat_provider.dart';
import 'package:prompt_generator/features/generator/data/sse.dart';
import 'package:prompt_generator/features/generator/domain/llm_provider.dart';
import 'package:prompt_generator/features/result/providers.dart';

Stream<List<int>> _bytes(String s) => Stream.value(utf8.encode(s));

MockClient _streaming(
  int status,
  String body, {
  void Function(http.BaseRequest)? onReq,
}) {
  return MockClient.streaming((req, _) async {
    onReq?.call(req);
    return http.StreamedResponse(_bytes(body), status);
  });
}

Future<Object?> _error(Future<void> Function() f) async {
  try {
    await f();
  } catch (e) {
    return e;
  }
  return null;
}

void main() {
  group('sseData', () {
    test('memisahkan event, mengabaikan komentar dan event:', () async {
      const raw =
          ': ping\n'
          'event: a\n'
          'data: {"x":1}\n'
          '\n'
          'data: satu\n'
          'data: dua\n'
          '\n'
          'data: akhir';
      expect(await sseData(_bytes(raw)).toList(), [
        '{"x":1}',
        'satu\ndua',
        'akhir',
      ]);
    });
  });

  group('AnthropicProvider', () {
    String sse(List<String> texts) {
      final b = StringBuffer()
        ..write('event: message_start\ndata: {"type":"message_start"}\n\n');
      for (final t in texts) {
        b.write(
          'event: content_block_delta\n'
          'data: ${jsonEncode({
            'type': 'content_block_delta',
            'index': 0,
            'delta': {'type': 'text_delta', 'text': t},
          })}\n\n',
        );
      }
      b.write('event: message_stop\ndata: {"type":"message_stop"}\n\n');
      return b.toString();
    }

    test('menggabungkan text_delta dan mengirim header + body benar', () async {
      http.BaseRequest? seen;
      final p = AnthropicProvider(
        apiKey: 'sk-test',
        clientFactory: () => _streaming(
          200,
          sse(['Ha', 'lo', ' dunia']),
          onReq: (r) => seen = r,
        ),
      );
      final out = await p
          .generate(system: 'SYS', user: 'USR', model: 'm-1')
          .join();
      expect(out, 'Halo dunia');
      expect(seen!.url.toString(), 'https://api.anthropic.com/v1/messages');
      expect(seen!.headers['x-api-key'], 'sk-test');
      expect(seen!.headers['anthropic-version'], AnthropicProvider.apiVersion);
      final body = jsonDecode((seen as http.Request).body) as Map;
      expect(body['model'], 'm-1');
      expect(body['stream'], true);
      expect(body['system'], 'SYS');
      expect((body['messages'] as List).first['content'], 'USR');
    });

    test('401 dipetakan ke GenErrorKind.key', () async {
      final p = AnthropicProvider(
        apiKey: 'bad',
        clientFactory: () => _streaming(401, '{"error":"x"}'),
      );
      final e = await _error(
        () => p.generate(system: 's', user: 'u', model: 'm').join(),
      );
      expect(e, isA<LlmException>());
      expect((e as LlmException).kind, GenErrorKind.key);
      expect(e.toString().contains('bad'), isFalse); // key tidak bocor
    });

    test('429 dipetakan ke quota', () async {
      final p = AnthropicProvider(
        apiKey: 'k',
        clientFactory: () => _streaming(429, ''),
      );
      final e = await _error(() => p.testConnection('m'));
      expect((e as LlmException).kind, GenErrorKind.quota);
    });

    test('SocketException dipetakan ke network', () async {
      final p = AnthropicProvider(
        apiKey: 'k',
        clientFactory: () => MockClient.streaming(
          (_, _) async => throw const SocketException('x'),
        ),
      );
      final e = await _error(
        () => p.generate(system: 's', user: 'u', model: 'm').join(),
      );
      expect((e as LlmException).kind, GenErrorKind.network);
    });

    test('timeout dipetakan ke timeout', () async {
      final p = AnthropicProvider(
        apiKey: 'k',
        idleTimeout: const Duration(milliseconds: 50),
        clientFactory: () => MockClient.streaming(
          (_, _) => Completer<http.StreamedResponse>().future,
        ),
      );
      final e = await _error(() => p.testConnection('m'));
      expect((e as LlmException).kind, GenErrorKind.timeout);
    });

    test('event error dalam stream dilaporkan', () async {
      final p = AnthropicProvider(
        apiKey: 'k',
        clientFactory: () => _streaming(
          200,
          'data: {"type":"error","error":{"type":"overloaded_error"}}\n\n',
        ),
      );
      final e = await _error(
        () => p.generate(system: 's', user: 'u', model: 'm').join(),
      );
      expect((e as LlmException).kind, GenErrorKind.quota);
    });

    test('testConnection sukses pada 200', () async {
      final p = AnthropicProvider(
        apiKey: 'k',
        clientFactory: () => _streaming(200, '{"content":[]}'),
      );
      await p.testConnection('m');
    });
  });

  group('OpenAiCompatProvider', () {
    test('membaca delta.content sampai [DONE]', () async {
      String chunk(String t) =>
          'data: ${jsonEncode({
            'choices': [
              {
                'delta': {'content': t},
              },
            ],
          })}\n\n';
      http.BaseRequest? seen;
      final p = OpenAiCompatProvider(
        apiKey: 'k',
        baseUrl: 'https://example.test/v1/',
        clientFactory: () => _streaming(
          200,
          '${chunk('A')}${chunk('B')}data: [DONE]\n\n${chunk('X')}',
          onReq: (r) => seen = r,
        ),
      );
      expect(await p.generate(system: 's', user: 'u', model: 'm').join(), 'AB');
      expect(seen!.url.toString(), 'https://example.test/v1/chat/completions');
      expect(seen!.headers['authorization'], 'Bearer k');
    });

    test('403 dipetakan ke key', () async {
      final p = OpenAiCompatProvider(
        apiKey: 'k',
        baseUrl: 'https://example.test/v1',
        clientFactory: () => MockClient((_) async => http.Response('no', 403)),
      );
      final e = await _error(() => p.testConnection('m'));
      expect((e as LlmException).kind, GenErrorKind.key);
    });
  });
}
