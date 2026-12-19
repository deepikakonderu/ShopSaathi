import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';
import '../client.dart';
import '../localization/app_strings.dart';
import '../services/api_services.dart';

class VoiceChatPage extends StatefulWidget {
  final String languageCode;
  final bool isOffline;
  final List<ChatMessage> initialMessages;
  final Future<void> Function() onRefreshDb;

  const VoiceChatPage({
    super.key,
    required this.languageCode,
    required this.isOffline,
    required this.initialMessages,
    required this.onRefreshDb,
  });

  @override
  State<VoiceChatPage> createState() => _VoiceChatPageState();
}

class _VoiceChatPageState extends State<VoiceChatPage> with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final ImagePicker _picker = ImagePicker();
  bool _isListening = false;
  late AnimationController _pulseController;
  final List<ChatMessage> _localMessages = [];

  String _tr(String key) => AppStrings.t(widget.languageCode, key);

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _localMessages.addAll(widget.initialMessages);
  }

  @override
  void didUpdateWidget(covariant VoiceChatPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialMessages != widget.initialMessages && _localMessages.isEmpty) {
      setState(() => _localMessages.addAll(widget.initialMessages));
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _sendText(String text, {bool isVoice = false}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _controller.clear();

    setState(() {
      _localMessages.add(ChatMessage(
        sender: 'OWNER',
        messageText: trimmed,
        intent: isVoice ? 'VOICE' : 'TEXT',
        needsClarification: false,
        createdAt: DateTime.now(),
      ));
    });
    _scrollToBottom();

    if (widget.isOffline) {
      setState(() {
        _localMessages.add(ChatMessage(
          sender: 'AI',
          messageText: _tr('saved_offline'),
          intent: 'OFFLINE',
          needsClarification: false,
          createdAt: DateTime.now(),
        ));
      });
      _scrollToBottom();
      return;
    }

    try {
      // Calls Serverpod -> updates Postgres -> returns AI reply
      final aiReply = await client.shop.processPrompt(trimmed);
      if (!mounted) return;
      setState(() => _localMessages.add(aiReply));
      _scrollToBottom();
      await widget.onRefreshDb();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _localMessages.add(ChatMessage(
          sender: 'AI',
          messageText: 'Database error: $e',
          intent: 'ERROR',
          needsClarification: false,
          createdAt: DateTime.now(),
        ));
      });
      _scrollToBottom();
    }
  }

  void _toggleVoice() {
    setState(() => _isListening = !_isListening);
    if (!_isListening) {
      _sendText('show stock', isVoice: true);
    }
  }

  Future<void> _pickBill() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    setState(() {
      _localMessages.add(ChatMessage(
        sender: 'OWNER',
        messageText: '${_tr('scan_bill')}: ${file.name}',
        intent: 'BILL_OCR',
        needsClarification: false,
        createdAt: DateTime.now(),
      ));
    });
    _scrollToBottom();
    await N8nWebhookService.sendEvent('bill-ocr', {'path': file.path});
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: _localMessages.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Try typing:\n• show stock\n• show dues\n• add 10 kg Salt at 25\n• reduce Ramesh due by 200',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.all(14),
                  itemCount: _localMessages.length,
                  itemBuilder: (context, i) => _ChatBubble(msg: _localMessages[i]),
                ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: _toggleVoice,
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final scale = _isListening ? 1.0 + (_pulseController.value * 0.14) : 1.0;
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: _isListening
                                ? [const Color(0xFFDC2626), const Color(0xFFF97316)]
                                : [const Color(0xFF0F766E), const Color(0xFF14B8A6)],
                          ),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_isListening ? Icons.stop_rounded : Icons.mic_rounded, color: Colors.white),
                            const SizedBox(width: 8),
                            Text(
                              _isListening ? _tr('listening') : _tr('tap_to_speak'),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  IconButton.filledTonal(onPressed: _pickBill, icon: const Icon(Icons.document_scanner_rounded)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onSubmitted: (v) => _sendText(v),
                      decoration: InputDecoration(
                        hintText: _tr('voice_hint'),
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(onPressed: () => _sendText(_controller.text), icon: const Icon(Icons.send_rounded)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatMessage msg;
  const _ChatBubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    final isUser = msg.sender == 'OWNER' || msg.sender == 'CUSTOMER';
    final bg = isUser ? const Color(0xFF0F766E) : Colors.white;
    final fg = isUser ? Colors.white : const Color(0xFF0F172A);
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: isUser ? null : Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (msg.intent != null && msg.intent!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  msg.intent!,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isUser ? Colors.white70 : const Color(0xFF0F766E)),
                ),
              ),
            Text(msg.messageText, style: TextStyle(color: fg)),
          ],
        ),
      ),
    );
  }
}