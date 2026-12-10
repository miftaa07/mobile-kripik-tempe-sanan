import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/chat_message.dart';
import '../services/chatbot_service.dart';

class ChatbotViewModel extends ChangeNotifier {
  final ChatbotService _chatbotService;

  ChatbotViewModel({ChatbotService? chatbotService})
    : _chatbotService = chatbotService ?? ChatbotService() {
    _addWelcomeMessage();
  }

  final List<ChatMessage> _messages = [];

  List<ChatMessage> get messages => List.unmodifiable(_messages);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void _addWelcomeMessage() {
    _messages.add(
      ChatMessage(
        message: 'Halo! 👋 Saya Sanan AI, asisten virtual Kampung Keripik Tempe Sanan. Ada yang ingin kamu ketahui tentang toko atau produk di Sanan?',
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
  }

  Future<void> sendMessage(String message) async {
    // Normalisasi input dan cegah request ganda saat chatbot sedang memproses.
    final text = message.trim();

    if (text.isEmpty || _isLoading) return;

    // Tolak input berlebih sebelum request dikirim ke backend.
    if (text.length > ChatbotService.maxInputCharacters) {
      _messages.add(
        ChatMessage(
          message: 'Pesan terlalu panjang. Maksimal 1000 karakter.',
          isUser: false,
          timestamp: DateTime.now(),
        ),
      );
      notifyListeners();
      return;
    }

    _messages.add(
      ChatMessage(message: text, isUser: true, timestamp: DateTime.now()),
    );

    // Gunakan loading sebagai pengunci agar satu proses berjalan sekaligus.
    _isLoading = true;
    notifyListeners();

    try {
      // Service memvalidasi response sebelum jawaban dipakai.
      final reply = await _chatbotService.sendMessage(text);

      _messages.add(
        ChatMessage(message: reply, isUser: false, timestamp: DateTime.now()),
      );
    } on ApiException catch (error) {
      // Tampilkan pesan error aman tanpa membocorkan detail backend.
      _messages.add(
        ChatMessage(
          message: error.message,
          isUser: false,
          timestamp: DateTime.now(),
        ),
      );
    } finally {
      // Buka kembali pengiriman setelah proses selesai.
      _isLoading = false;
      notifyListeners();
    }
  }
}
