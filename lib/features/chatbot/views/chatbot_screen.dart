import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../viewmodels/chatbot_view_model.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  static const Color primaryColor = Color(0xFF784322);
  static const Color backgroundColor = Color(0xFFF8F4EF);
  static const Color textColor = Color(0xFF39312B);

  late final ChatbotViewModel _viewModel;

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _viewModel = ChatbotViewModel();
    _viewModel.addListener(_scrollToBottom);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void _sendMessage([String? customMessage]) {
    // Jangan kirim pesan kosong atau saat chatbot masih memproses.
    final message = (customMessage ?? _controller.text).trim();

    if (message.isEmpty || _viewModel.isLoading) return;

    _controller.clear();
    _viewModel.sendMessage(message);
  }

  void _handleQuickAction(String label, String message) {
    _sendMessage(message);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: AnimatedBuilder(
              animation: _viewModel,
              builder: (context, _) {
                final messages = _viewModel.messages;

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(14, 18, 14, 12),
                  itemCount: messages.length + (_viewModel.isLoading ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == messages.length) {
                      return const _TypingIndicator();
                    }

                    return _ChatBubble(message: messages[index]);
                  },
                );
              },
            ),
          ),

          _buildQuickActions(),
          _buildInput(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: backgroundColor,
      foregroundColor: textColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: 0,
      title: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: const Color(0xFFF7E5DA),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: Color(0xFFB96B48),
              size: 23,
            ),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sanan AI',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              SizedBox(height: 3),
              Row(
                children: [
                  Icon(Icons.circle, color: Colors.green, size: 7),
                  SizedBox(width: 5),
                  Text(
                    'Temanmu jelajah kampung sanan',
                    style: TextStyle(fontSize: 10, color: Colors.black54),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Tutup chatbot',
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close, size: 23),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Container(
      width: double.infinity,
      color: backgroundColor,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      child: Wrap(
        spacing: 7,
        runSpacing: 8,
        children: [
          _QuickAction(
            icon: Icons.shopping_bag_outlined,
            label: 'Lihat varian',
            onTap: () => _handleQuickAction(
              'Lihat varian',
              'Apa saja varian keripik tempe yang tersedia?',
            ),
          ),
          _QuickAction(
            icon: Icons.attach_money,
            label: 'Cek harga',
            onTap: () =>
                _handleQuickAction('Cek harga', 'Berapa harga keripik tempe?'),
          ),
          _QuickAction(
            icon: Icons.palette_outlined,
            label: 'Cara pesan',
            onTap: () => _handleQuickAction(
              'Cara pesan',
              'Bagaimana cara memesan keripik tempe?',
            ),
          ),
          _QuickAction(
            icon: Icons.location_on_outlined,
            label: 'Lokasi toko',
            onTap: () => _handleQuickAction(
              'Lokasi toko',
              'Di mana lokasi toko keripik tempe Sanan?',
            ),
          ),
          _QuickAction(
            icon: Icons.menu_book_outlined,
            label: 'Cerita kami',
            onTap: () => _handleQuickAction(
              'Cerita kami',
              'Ceritakan tentang Kampung Keripik Tempe Sanan.',
            ),
          ),
          _QuickAction(
            icon: Icons.access_time,
            label: 'Jam buka & kirim',
            onTap: () => _handleQuickAction(
              'Jam buka & kirim',
              'Bagaimana jam buka toko dan layanan pengirimannya?',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      color: backgroundColor,
      padding: const EdgeInsets.fromLTRB(14, 5, 14, 12),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textCapitalization: TextCapitalization.sentences,
                minLines: 1,
                maxLines: 4,
                onSubmitted: (_) => _sendMessage(),
                decoration: InputDecoration(
                  hintText: 'Tulis pertanyaanmu...',
                  hintStyle: const TextStyle(
                    color: Colors.black38,
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFEDE6DE),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 17,
                    vertical: 13,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            AnimatedBuilder(
              animation: _viewModel,
              builder: (context, _) {
                return Container(
                  width: 43,
                  height: 43,
                  decoration: const BoxDecoration(
                    color: primaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    // Nonaktifkan tombol kirim saat request sedang berjalan.
                    onPressed: _viewModel.isLoading ? null : _sendMessage,
                    icon: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _viewModel.removeListener(_scrollToBottom);
    _viewModel.dispose();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const _ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            const CircleAvatar(
              radius: 11,
              backgroundColor: Color(0xFFF1DED0),
              child: Icon(
                Icons.auto_awesome,
                color: Color(0xFFB96B48),
                size: 12,
              ),
            ),
            const SizedBox(width: 7),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.76,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              decoration: BoxDecoration(
                color: isUser ? const Color(0xFF784322) : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(15),
                  topRight: const Radius.circular(15),
                  bottomLeft: Radius.circular(isUser ? 15 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 15),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.035),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                message.message,
                style: TextStyle(
                  color: isUser ? Colors.white : const Color(0xFF39312B),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE9DED4)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: const Color(0xFF956044)),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF55463B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(left: 28, bottom: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Sanan AI sedang mengetik...',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 11,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }
}
