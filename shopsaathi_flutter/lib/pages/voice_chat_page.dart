import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';
import '../client.dart';
import '../localization/app_strings.dart';
import '../services/voice_player.dart';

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

class _VoiceChatPageState extends State<VoiceChatPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final ImagePicker _picker = ImagePicker();
  final AudioRecorder _audioRecorder = AudioRecorder();
  final VoicePlayer _voicePlayer = VoicePlayer();

  bool _isListening = false;
  bool _isTranscribing = false;
  bool _isScanningBill = false;
  bool _autoSpeak = true;
  int? _loadingSpeechIndex;
  int? _speakingIndex;
  int _speakRequestId = 0;
  late AnimationController _pulseController;
  final List<ChatMessage> _localMessages = [];

  String _tr(String key) => AppStrings.t(widget.languageCode, key);

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _localMessages.addAll(widget.initialMessages);
    _scrollToBottom(animate: false);
  }

  @override
  void didUpdateWidget(covariant VoiceChatPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialMessages != widget.initialMessages &&
        _localMessages.isEmpty) {
      setState(() => _localMessages.addAll(widget.initialMessages));
      _scrollToBottom(animate: false);
    }
  }

  @override
  void dispose() {
    _voicePlayer.dispose();
    _audioRecorder.dispose();
    _pulseController.dispose();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      if (animate) {
        _scroll.animateTo(
          0.0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      } else {
        _scroll.jumpTo(0.0);
      }
    });
  }

  Future<void> _sendText(String text, {bool isVoice = false}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    if (_autoSpeak) {
      _voicePlayer.unlock();
    }
    _controller.clear();

    setState(() {
      _localMessages.add(
        ChatMessage(
          sender: 'OWNER',
          messageText: trimmed,
          intent: isVoice ? 'VOICE' : 'TEXT',
          needsClarification: false,
          createdAt: DateTime.now(),
        ),
      );
    });
    _scrollToBottom();

    if (widget.isOffline) {
      setState(() {
        _localMessages.add(
          ChatMessage(
            sender: 'AI',
            messageText: _tr('saved_offline'),
            intent: 'OFFLINE',
            needsClarification: false,
            createdAt: DateTime.now(),
          ),
        );
      });
      _scrollToBottom();
      return;
    }

    try {
      final aiReply = await client.shop.processPrompt(trimmed);
      if (!mounted) return;
      late int replyIndex;
      setState(() {
        _localMessages.add(aiReply);
        replyIndex = _localMessages.length - 1;
      });
      _scrollToBottom();
      if (_autoSpeak) {
        _speakMessage(replyIndex, aiReply.messageText);
      }
      await widget.onRefreshDb();
      _scrollToBottom(animate: false);
    } catch (e) {
      if (!mounted) return;
      final errorMsg = 'Database error: $e';
      late int errorIndex;
      setState(() {
        _localMessages.add(
          ChatMessage(
            sender: 'AI',
            messageText: errorMsg,
            intent: 'ERROR',
            needsClarification: false,
            createdAt: DateTime.now(),
          ),
        );
        errorIndex = _localMessages.length - 1;
      });
      _scrollToBottom();
      if (_autoSpeak) {
        _speakMessage(errorIndex, errorMsg);
      }
    }
  }

  void _stopSpeaking() {
    _speakRequestId++;
    _voicePlayer.stop();
    if (!mounted) return;
    setState(() {
      _loadingSpeechIndex = null;
      _speakingIndex = null;
    });
  }

  Future<void> _speakMessage(int index, String text) async {
    if (widget.isOffline || text.trim().isEmpty) return;

    if (_speakingIndex == index || _loadingSpeechIndex == index) {
      _stopSpeaking();
      return;
    }

    _voicePlayer.unlock();
    _voicePlayer.stop();
    final requestId = ++_speakRequestId;
    setState(() {
      _loadingSpeechIndex = index;
      _speakingIndex = null;
    });

    try {
      final result = await client.voice.synthesizeSpeech(
        text,
        languageCode:
            widget.languageCode.isEmpty ? 'en-IN' : widget.languageCode,
        voice: 'Shivani',
      );
      if (!mounted || requestId != _speakRequestId) return;

      final error = result['error'];
      final audioBase64 = result['audioBase64'];
      if (error != null && error.isNotEmpty) {
        debugPrint('Voice TTS error: $error');
        setState(() => _loadingSpeechIndex = null);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Voice playback failed: $error')),
        );
        return;
      }
      if (audioBase64 == null || audioBase64.isEmpty) {
        setState(() => _loadingSpeechIndex = null);
        return;
      }

      final mimeType = result['mimeType'] ?? 'audio/mpeg';

      setState(() {
        _loadingSpeechIndex = null;
        _speakingIndex = index;
      });

      await _voicePlayer.playBase64(
        audioBase64,
        mimeType: mimeType,
        onComplete: () {
          if (!mounted || requestId != _speakRequestId) return;
          setState(() => _speakingIndex = null);
        },
      );
    } catch (e) {
      if (!mounted || requestId != _speakRequestId) return;
      debugPrint('Voice playback error: $e');
      setState(() {
        _loadingSpeechIndex = null;
        _speakingIndex = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not auto-play voice ($e). Tap the speaker icon on the reply.',
          ),
        ),
      );
    }
  }

  Future<void> _toggleVoice() async {
    if (_isTranscribing) return;

    if (!_isListening) {
      _stopSpeaking();
      final hasPermission = await _audioRecorder.hasPermission();
      if (!hasPermission) {
        if (!mounted) return;
        setState(() {
          _localMessages.add(
            ChatMessage(
              sender: 'AI',
              messageText: 'Microphone permission denied.',
              intent: 'ERROR',
              needsClarification: false,
              createdAt: DateTime.now(),
            ),
          );
        });
        _scrollToBottom();
        return;
      }

      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: '',
      );
      if (!mounted) return;
      setState(() => _isListening = true);
    } else {
      if (_autoSpeak) {
        _voicePlayer.unlock();
      }
      setState(() {
        _isListening = false;
        _isTranscribing = true;
      });

      try {
        final recordedPath = await _audioRecorder.stop();
        if (recordedPath == null || recordedPath.isEmpty) {
          throw Exception('No audio was recorded.');
        }

        final audioResponse = await http.get(Uri.parse(recordedPath));
        final Uint8List audioBytes = audioResponse.bodyBytes;
        if (audioBytes.isEmpty) {
          throw Exception('No audio data was captured.');
        }

        final result = await client.voice.transcribeAudio(
          ByteData.sublistView(audioBytes),
          languageCode: widget.languageCode.isEmpty
              ? 'indic-auto'
              : widget.languageCode,
        );

        final error = result['error'];
        if (error != null && error.isNotEmpty) {
          throw Exception(error);
        }

        final transcript = result['transcript'] ?? '';
        if (transcript.isNotEmpty) {
          await _sendText(transcript, isVoice: true);
        } else {
          if (!mounted) return;
          const retryText = 'Could not hear clearly. Please try again.';
          late int replyIndex;
          setState(() {
            _localMessages.add(
              ChatMessage(
                sender: 'AI',
                messageText: retryText,
                intent: 'VOICE',
                needsClarification: true,
                createdAt: DateTime.now(),
              ),
            );
            replyIndex = _localMessages.length - 1;
          });
          _scrollToBottom();
          if (_autoSpeak) {
            _speakMessage(replyIndex, retryText);
          }
        }
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _localMessages.add(
            ChatMessage(
              sender: 'AI',
              messageText: 'Voice error: $e',
              intent: 'ERROR',
              needsClarification: false,
              createdAt: DateTime.now(),
            ),
          );
        });
        _scrollToBottom();
      } finally {
        if (mounted) {
          setState(() => _isTranscribing = false);
        }
      }
    }
  }

  Future<void> _pickBill() async {
    if (_isScanningBill) return;
    if (widget.isOffline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot scan bill while offline.')),
      );
      return;
    }

    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null || !mounted) return;

    setState(() {
      _isScanningBill = true;
      _localMessages.add(
        ChatMessage(
          sender: 'OWNER',
          messageText: '${_tr('scan_bill')}: ${file.name}',
          intent: 'BILL_OCR',
          needsClarification: false,
          createdAt: DateTime.now(),
        ),
      );
    });
    _scrollToBottom();

    try {
      final bytes = await file.readAsBytes();
      final lowerName = file.name.toLowerCase();
      final mimeType = lowerName.endsWith('.png')
          ? 'image/png'
          : lowerName.endsWith('.webp')
              ? 'image/webp'
              : 'image/jpeg';

      final jsonStr = await client.bill.extractBillItemsJson(
        ByteData.sublistView(bytes),
        mimeType: mimeType,
      );
      if (!mounted) return;

      final decoded = jsonDecode(jsonStr);
      final items = (decoded is List) ? decoded : [];

      if (items.isEmpty) {
        setState(() {
          _localMessages.add(
            ChatMessage(
              sender: 'AI',
              messageText:
                  'Could not find any readable items in that bill image.',
              intent: 'BILL_OCR',
              needsClarification: true,
              createdAt: DateTime.now(),
            ),
          );
        });
        _scrollToBottom();
        return;
      }

      final selected = await _showBillReviewDialog(items);
      if (selected == null || selected.isEmpty || !mounted) return;

      for (final item in selected) {
        final qty = (item['qty'] is num)
            ? (item['qty'] as num).toStringAsFixed(0)
            : (item['qty'] ?? '1').toString();
        final unit = (item['unit'] ?? 'pcs').toString();
        final name = (item['name'] ?? '').toString();
        final price = (item['price'] is num)
            ? (item['price'] as num).toStringAsFixed(0)
            : (item['price'] ?? '0').toString();
        await _sendText('add $qty $unit $name at $price');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _localMessages.add(
          ChatMessage(
            sender: 'AI',
            messageText: 'Bill extraction error: $e',
            intent: 'ERROR',
            needsClarification: false,
            createdAt: DateTime.now(),
          ),
        );
      });
      _scrollToBottom();
    } finally {
      if (mounted) {
        setState(() => _isScanningBill = false);
      }
    }
  }

  Future<List?> _showBillReviewDialog(List items) async {
    final checked = List.filled(items.length, true);
    return showDialog<List>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text('Extracted Items (${items.length})'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: items.length,
              itemBuilder: (_, i) {
                final item = items[i];
                return CheckboxListTile(
                  value: checked[i],
                  onChanged: (v) =>
                      setDialogState(() => checked[i] = v ?? false),
                  title: Text(
                    (item['name'] ?? '').toString(),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${item['qty']} ${item['unit']} • ₹${item['price']} each',
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0F766E),
              ),
              onPressed: () {
                final chosen = [];
                for (var i = 0; i < items.length; i++) {
                  if (checked[i]) {
                    chosen.add(items[i]);
                  }
                }
                Navigator.pop(ctx, chosen);
              },
              icon: const Icon(Icons.check_circle_rounded, size: 18),
              label: const Text('Add to Stock'),
            ),
          ],
        ),
      ),
    );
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
                  reverse: true,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.all(14),
                  itemCount: _localMessages.length,
                  itemBuilder: (context, i) {
                    final msgIndex = _localMessages.length - 1 - i;
                    final msg = _localMessages[msgIndex];
                    return _ChatBubble(
                      key: ValueKey(
                        '${msg.sender}_${msgIndex}_${msg.createdAt.millisecondsSinceEpoch}',
                      ),
                      msg: msg,
                      isSpeaking: _speakingIndex == msgIndex,
                      isLoadingAudio: _loadingSpeechIndex == msgIndex,
                      onSpeak: () =>
                          _speakMessage(msgIndex, msg.messageText),
                    );
                  },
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
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: _toggleVoice,
                    child: AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        final scale = _isListening
                            ? 1.0 + (_pulseController.value * 0.14)
                            : 1.0;
                        return Transform.scale(
                          scale: scale,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: _isListening
                                    ? [
                                        const Color(0xFFDC2626),
                                        const Color(0xFFF97316),
                                      ]
                                    : _isTranscribing
                                        ? [
                                            const Color(0xFF475569),
                                            const Color(0xFF64748B),
                                          ]
                                        : [
                                            const Color(0xFF0F766E),
                                            const Color(0xFF14B8A6),
                                          ],
                              ),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_isTranscribing)
                                  const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                else
                                  Icon(
                                    _isListening
                                        ? Icons.stop_rounded
                                        : Icons.mic_rounded,
                                    color: Colors.white,
                                  ),
                                const SizedBox(width: 8),
                                Text(
                                  _isTranscribing
                                      ? 'Transcribing...'
                                      : _isListening
                                          ? _tr('listening')
                                          : _tr('tap_to_speak'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: _autoSpeak
                        ? 'Agent voice reply ON (${widget.languageCode})'
                        : 'Agent voice reply OFF',
                    onPressed: () {
                      setState(() => _autoSpeak = !_autoSpeak);
                      if (!_autoSpeak) {
                        _stopSpeaking();
                      }
                    },
                    icon: Icon(
                      _autoSpeak
                          ? Icons.volume_up_rounded
                          : Icons.volume_off_rounded,
                      color: _autoSpeak
                          ? const Color(0xFF0F766E)
                          : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: _isScanningBill ? null : _pickBill,
                    icon: _isScanningBill
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.document_scanner_rounded),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onSubmitted: (v) => _sendText(v),
                      decoration: InputDecoration(
                        hintText: _tr('voice_hint'),
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: () => _sendText(_controller.text),
                    icon: const Icon(Icons.send_rounded),
                  ),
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
  final bool isSpeaking;
  final bool isLoadingAudio;
  final VoidCallback onSpeak;

  const _ChatBubble({
    super.key,
    required this.msg,
    required this.isSpeaking,
    required this.isLoadingAudio,
    required this.onSpeak,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = msg.sender == 'OWNER' || msg.sender == 'CUSTOMER';
    final bg = isUser ? const Color(0xFF0F766E) : Colors.white;
    final fg = isUser ? Colors.white : const Color(0xFF0F172A);
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: isUser ? null : Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if ((msg.intent != null && msg.intent!.isNotEmpty) || !isUser)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (msg.intent != null && msg.intent!.isNotEmpty)
                      Flexible(
                        child: Text(
                          msg.intent!,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isUser
                                ? Colors.white70
                                : const Color(0xFF0F766E),
                          ),
                        ),
                      ),
                    if (!isUser) ...[
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: onSpeak,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: isLoadingAudio
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF0F766E),
                                  ),
                                )
                              : Icon(
                                  isSpeaking
                                      ? Icons.stop_circle_rounded
                                      : Icons.volume_up_rounded,
                                  size: 16,
                                  color: isSpeaking
                                      ? const Color(0xFFDC2626)
                                      : const Color(0xFF0F766E),
                                ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            Text(msg.messageText, style: TextStyle(color: fg)),
          ],
        ),
      ),
    );
  }
}
