import 'dart:convert';

import 'package:http/http.dart' as http;

class ChatbotService {
  // Alamat FastAPI dari Android Emulator
  static const String baseUrl = 'http://10.0.2.2:8000';

  Future<String> sendMessage(String message) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/chat'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'message': message}),
          )
          .timeout(const Duration(seconds: 90));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['reply'] ?? 'Maaf, belum ada jawaban.';
      }

      throw Exception(
        'Server error: ${response.statusCode} - ${response.body}',
      );
    } catch (e) {
      throw Exception('Gagal menghubungi Sanan AI: $e');
    }
  }
}
