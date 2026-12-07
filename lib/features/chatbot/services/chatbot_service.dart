import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_exception.dart';

class ChatbotService {
  // Alamat FastAPI di Railway (Production)
  static const String baseUrl =
      'https://'
      'pbl-kampung-sanan-tempe-aichatbot-production'
      '.up.railway.app';

  static const int maxInputCharacters = 1000;

  static const int maxReplyCharacters = 4000;

  final http.Client _client;

  ChatbotService({http.Client? client}) : _client = client ?? http.Client();

  Future<String> sendMessage(String message) async {
    final text = message.trim();
    if (text.isEmpty) {
      throw const ApiException('Pesan tidak boleh kosong.');
    }
    if (text.length > maxInputCharacters) {
      throw const ApiException(
        'Pesan terlalu panjang. Maksimal 1000 karakter.',
      );
    }

    late final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('$baseUrl/api/chat'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'message': text}),
          )
          .timeout(const Duration(seconds: 90));
    } on TimeoutException {
      throw const ApiException(
        'Waktu tunggu habis. Periksa koneksi lalu coba lagi.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Koneksi ke Sanan AI gagal. Periksa jaringan lalu coba lagi.',
      );
    }

    if (response.statusCode != 200) {
      throw ApiException.forStatusCode(response.statusCode);
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const ApiException('Jawaban Sanan AI tidak dapat dibaca.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const ApiException('Jawaban Sanan AI tidak valid.');
    }

    final reply = decoded['reply'];
    if (reply is! String) {
      throw const ApiException('Jawaban Sanan AI tidak valid.');
    }

    final sanitizedReply = reply.trim();
    if (sanitizedReply.isEmpty || sanitizedReply.length > maxReplyCharacters) {
      throw const ApiException('Jawaban Sanan AI tidak valid.');
    }

    return sanitizedReply;
  }
}
