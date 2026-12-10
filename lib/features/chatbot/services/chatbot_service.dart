import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_exception.dart';

class ChatbotService {
  // Endpoint FastAPI produksi; HTTPS melindungi data saat dikirim.
  static const String baseUrl =
      'https://'
      'pbl-kampung-sanan-tempe-aichatbot-production'
      '.up.railway.app';

  // Batasi input agar request tidak terlalu besar.
  static const int maxInputCharacters = 1000;

  // Batasi jawaban agar response tetap aman dan tidak berlebihan.
  static const int maxReplyCharacters = 4000;

  final http.Client _client;

  ChatbotService({http.Client? client}) : _client = client ?? http.Client();

  Future<String> sendMessage(String message) async {
    // Normalisasi dan tolak input kosong atau terlalu panjang.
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
      // Kirim pesan sebagai JSON dan batasi waktu tunggu.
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
      // Ubah timeout menjadi pesan yang mudah dipahami.
      throw const ApiException(
        'Waktu tunggu habis. Periksa koneksi lalu coba lagi.',
      );
    } on http.ClientException {
      // Jangan tampilkan detail jaringan internal.
      throw const ApiException(
        'Koneksi ke Sanan AI gagal. Periksa jaringan lalu coba lagi.',
      );
    }

    // Terima hanya status sukses; status lain dipetakan ke pesan umum.
    if (response.statusCode != 200) {
      throw ApiException.forStatusCode(response.statusCode);
    }

    final dynamic decoded;
    try {
      // Pastikan response dapat dibaca sebagai JSON.
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const ApiException('Jawaban Sanan AI tidak dapat dibaca.');
    }

    // Pastikan response berbentuk objek JSON.
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException('Jawaban Sanan AI tidak valid.');
    }

    final reply = decoded['reply'];
    // Pastikan jawaban berasal dari field reply yang bertipe String.
    if (reply is! String) {
      throw const ApiException('Jawaban Sanan AI tidak valid.');
    }

    final sanitizedReply = reply.trim();
    // Tolak jawaban kosong atau melebihi batas maksimal.
    if (sanitizedReply.isEmpty || sanitizedReply.length > maxReplyCharacters) {
      throw const ApiException('Jawaban Sanan AI tidak valid.');
    }

    // Kembalikan jawaban yang sudah dibersihkan dan divalidasi.
    return sanitizedReply;
  }
}
