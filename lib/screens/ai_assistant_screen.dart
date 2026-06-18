import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import '../providers/app_state_providers.dart';
import '../utils/stress_analyzer.dart';
import '../utils/theme.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({required this.text, required this.isUser, DateTime? timestamp})
      : timestamp = timestamp ?? DateTime.now();
}

class AiAssistantScreen extends ConsumerStatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  ConsumerState<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends ConsumerState<AiAssistantScreen> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _isSpeaking = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initTts();
    _addBotMessage(
        "Hi, I'm your Mirror AI companion. How are you feeling today? You can type or tap the mic to speak.");
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('en');
    await _tts.setSpeechRate(0.5);
    await _tts.setPitch(1.0);
  }

  void _addUserMessage(String text) {
    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
    });
    _scrollToBottom();
  }

  void _addBotMessage(String text) {
    setState(() {
      _messages.add(ChatMessage(text: text, isUser: false));
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _generateResponse(String userInput) {
    final lower = userInput.toLowerCase();
    if (lower.contains('anxious') || lower.contains('stress') || lower.contains('worry') || lower.contains('panic')) {
      return "I hear you. Let's take a moment. Breathe in for 4 counts, hold for 4, exhale for 4. You are safe. Would you like a guided breathing exercise?";
    } else if (lower.contains('sad') || lower.contains('down') || lower.contains('depressed')) {
      return "It's okay to feel sad. Sometimes small steps help. Can you name three things you're grateful for today? I'll listen.";
    } else if (lower.contains('tired') || lower.contains('exhausted') || lower.contains('sleep')) {
      return "Rest is essential. Could you close your eyes for 60 seconds? I'll keep time for you. Ready?";
    } else if (lower.contains('angry') || lower.contains('frustrated')) {
      return "Anger is a signal. Let's channel it – try squeezing your fists for 5 seconds, then release. Feel the tension melt away.";
    } else if (lower.contains('calm') || lower.contains('relax') || lower.contains('peace')) {
      return "That's wonderful! I'm glad you're feeling calm. Let's maintain this peace – visualise a gentle wave washing over you.";
    } else if (lower.contains('help') || lower.contains('emergency')) {
      return "If you're in crisis, please reach out to a trusted contact or a helpline. You are not alone. I'm here to support you.";
    } else if (lower.contains('thank')) {
      return "You're welcome. I'm always here for you. Remember to check your stress metrics on the home screen.";
    } else {
      return "Thanks for sharing. How about we do a quick body scan? Close your eyes and notice your breath for 30 seconds. Let me know when you're ready to continue.";
    }
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty || _isProcessing) return;
    _textController.clear();
    _addUserMessage(text);

    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(milliseconds: 600));

    final response = _generateResponse(text);
    _addBotMessage(response);

    await _tts.speak(response);
    setState(() => _isSpeaking = true);
    _tts.setCompletionHandler(() => setState(() => _isSpeaking = false));

    setState(() => _isProcessing = false);
  }

  Future<void> _startVoiceInput() async {
    bool available = await _speech.initialize();
    if (available) {
      setState(() => _isListening = true);
      try {
        await _speech.listen(
          onResult: (result) {
            setState(() => _isListening = false);
            final spoken = result.recognizedWords;
            if (spoken.isNotEmpty) {
              _sendMessage(spoken);
            } else {
              // If empty, just show a small hint
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('I didn\'t catch that. Please try again or type.'),
                  duration: Duration(seconds: 2),
                ),
              );
            }
          },
        );
      } catch (e) {
        setState(() => _isListening = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Voice input error: $e')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Speech recognition not available.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? Colors.black.withOpacity(0.85) : Colors.white.withOpacity(0.85);
    final stressData = ref.watch(stressStreamProvider).valueOrNull;
    final level = stressData != null ? StressAnalyzer.analyze(stressData) : null;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Mirror AI', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        actions: [
          if (level != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Chip(
                label: Text('Stress: ${level.toString().split('.').last}'),
                backgroundColor: level == StressLevel.high
                    ? MirrorTheme.alertRed.withOpacity(0.3)
                    : MirrorTheme.calmTeal.withOpacity(0.3),
                labelStyle: const TextStyle(fontSize: 12),
              ),
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF0A0F14), const Color(0xFF1A1F2A)]
                : [const Color(0xFFEFF3F8), const Color(0xFFF9FAFC)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final msg = _messages[index];
                    return _buildMessageBubble(msg, isDark, bgColor);
                  },
                ),
              ),
              if (_isProcessing)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: MirrorTheme.calmTeal,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text('Mirror is thinking...', style: TextStyle(fontSize: 13, color: Colors.grey)),
                    ],
                  ),
                ),
              _buildInputBar(context, bgColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg, bool isDark, Color bgColor) {
    final isUser = msg.isUser;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: MirrorTheme.calmTeal.withOpacity(0.2),
              child: const Icon(Icons.auto_awesome, size: 18, color: MirrorTheme.calmTeal),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: isUser ? const Radius.circular(20) : const Radius.circular(4),
                bottomRight: isUser ? const Radius.circular(4) : const Radius.circular(20),
              ),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isUser
                        ? MirrorTheme.calmTeal.withOpacity(isDark ? 0.5 : 0.8)
                        : bgColor,
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: Text(
                    msg.text,
                    style: TextStyle(
                      color: isUser ? Colors.white : (isDark ? Colors.white : Colors.black87),
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.left,
                  ),
                ),
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: MirrorTheme.softLavender.withOpacity(0.2),
              child: const Icon(Icons.person, size: 18, color: MirrorTheme.softLavender),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInputBar(BuildContext context, Color bgColor) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              _isListening ? Icons.mic : Icons.mic_none,
              color: _isListening ? Colors.redAccent : null,
            ),
            onPressed: _isListening ? null : _startVoiceInput,
            tooltip: 'Voice input',
          ),
          Expanded(
            child: TextField(
              controller: _textController,
              decoration: const InputDecoration(
                hintText: 'Type a message...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 8),
              ),
              onSubmitted: (value) => _sendMessage(value),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send_rounded),
            onPressed: _isProcessing ? null : () => _sendMessage(_textController.text),
            color: MirrorTheme.calmTeal,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _tts.stop();
    super.dispose();
  }
}