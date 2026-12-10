import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:kampung_keripik_tempe/core/network/api_exception.dart';
import 'package:kampung_keripik_tempe/features/chatbot/services/chatbot_service.dart';
import 'package:kampung_keripik_tempe/features/chatbot/viewmodels/chatbot_view_model.dart';

void main() {
  // Bukti: input kosong/terlalu panjang ditolak sebelum request dibuat.
  test(
    'empty and overlong messages are rejected before making a request',
    () async {
      var requestCount = 0;
      final client = MockClient((_) async {
        requestCount++;
        return http.Response('{"reply":"ok"}', 200);
      });
      final service = ChatbotService(client: client);

      await expectLater(
        service.sendMessage('  '),
        throwsA(isA<ApiException>()),
      );
      await expectLater(
        service.sendMessage('a' * (ChatbotService.maxInputCharacters + 1)),
        throwsA(isA<ApiException>()),
      );

      expect(requestCount, 0);
      client.close();
    },
  );

  // Bukti: ViewModel menolak input berlebih tanpa membuat request.
  test('view model reports overlong input without sending it', () async {
    var requestCount = 0;
    final client = MockClient((_) async {
      requestCount++;
      return http.Response('{"reply":"ok"}', 200);
    });
    final viewModel = ChatbotViewModel(
      chatbotService: ChatbotService(client: client),
    );

    await viewModel.sendMessage('a' * (ChatbotService.maxInputCharacters + 1));

    expect(requestCount, 0);
    expect(
      viewModel.messages.last.message,
      'Pesan terlalu panjang. Maksimal 1000 karakter.',
    );

    viewModel.dispose();
    client.close();
  });

  // Bukti: input dipangkas dan response reply harus berupa String.
  test(
    'chatbot sends trimmed text and accepts a bounded string reply',
    () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/chat');
        expect(jsonDecode(request.body), {'message': 'halo'});
        return http.Response(jsonEncode({'reply': '  Halo!  '}), 200);
      });
      final service = ChatbotService(client: client);

      expect(await service.sendMessage(' halo '), 'Halo!');
      client.close();
    },
  );

  // Bukti: error API tidak menampilkan response body backend.
  test('API errors do not expose response bodies', () async {
    for (final statusCode in [400, 401, 403, 429, 500]) {
      final client = MockClient((_) async {
        return http.Response('internal-secret-from-server', statusCode);
      });
      final service = ChatbotService(client: client);

      try {
        await service.sendMessage('halo');
        fail('Expected status $statusCode to throw an ApiException.');
      } on ApiException catch (error) {
        expect(error.message, isNot(contains('internal-secret-from-server')));
        expect(error.message, isNotEmpty);
      } finally {
        client.close();
      }
    }
  });

  // Bukti: JSON rusak, tipe salah, dan reply terlalu panjang ditolak.
  test('malformed, non-string, and oversized replies are rejected', () async {
    final responses = [
      http.Response('not-json', 200),
      http.Response(jsonEncode({'reply': 123}), 200),
      http.Response(
        jsonEncode({'reply': 'a' * (ChatbotService.maxReplyCharacters + 1)}),
        200,
      ),
    ];

    for (final response in responses) {
      final client = MockClient((_) async => response);
      final service = ChatbotService(client: client);

      await expectLater(
        service.sendMessage('halo'),
        throwsA(isA<ApiException>()),
      );
      client.close();
    }
  });
}
