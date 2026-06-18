import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter/services.dart';
import '../utils/theme.dart';
import '../widgets/glass_card.dart';

class VoiceModeScreen extends StatefulWidget {
  const VoiceModeScreen({super.key});

  @override
  State<VoiceModeScreen> createState() => _VoiceModeScreenState();
}

class _VoiceModeScreenState extends State<VoiceModeScreen> with SingleTickerProviderStateMixin {
  late stt.SpeechToText _speech;
  late FlutterTts _tts;
  bool _isListening = false;
  String _transcription = "Press the microphone array below to speak...";
  String _aiReply = "";
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _tts = FlutterTts();
    _waveController = AnimationController(duration: const Duration(milliseconds: 1200), vsync: this);
    _initVoiceSystem();
  }

  void _initVoiceSystem() async {
    await _speech.initialize();
    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.42);
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        HapticFeedback.heavyImpact();
        setState(() {
          _isListening = true;
          _waveController.repeat(reverse: true);
        });
        _speech.listen(onResult: (val) {
          setState(() {
            _transcription = val.recognizedWords;
            if (val.finalResult) {
              _stopListeningAndRespond();
            }
          });
        });
      }
    } else {
      _stopListeningAndRespond();
    }
  }

  void _stopListeningAndRespond() {
    setState(() {
      _isListening = false;
      _waveController.stop();
    });
    _speech.stop();
    _triggerAIVoiceResponse();
  }

  void _triggerAIVoiceResponse() {
    setState(() {
      _aiReply = "Synchronizing metrics. Continue to release tension. Your current heart rate is down-regulating beautifully.";
    });
    _tts.speak(_aiReply);
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1318),
      appBar: AppBar(
        title: const Text('Acoustic Voice Bridge', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _isListening ? "BIO-ACOUSTIC LINK ACTIVE" : "SYSTEM STANDBY",
              style: const TextStyle(color: MirrorTheme.calmTeal, fontSize: 13, letterSpacing: 1.5, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            Center(
              child: GestureDetector(
                onTap: _listen,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 1.0, end: 1.15).animate(
                    CurvedAnimation(parent: _waveController, curve: Curves.easeInOut),
                  ),
                  child: GlassCard(
                    borderRadius: 100,
                    padding: const EdgeInsets.all(32),
                    customColor: _isListening ? MirrorTheme.calmTeal.withOpacity(0.25) : Colors.white.withOpacity(0.05),
                    child: Icon(
                      _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                      color: MirrorTheme.calmTeal,
                      size: 56,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 56),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Input Logging: \"$_transcription\"",
                    style: const TextStyle(color: Colors.white70, fontSize: 15, fontStyle: FontStyle.italic, height: 1.4),
                    textAlign: TextAlign.center,
                  ),
                  if (_aiReply.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(color: Colors.white12),
                    ),
                    Text(
                      _aiReply,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600, height: 1.4),
                      textAlign: TextAlign.center,
                    ),
                  ]
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}