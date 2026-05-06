import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import '../theme/app_theme.dart';
import '../utils/ui_helpers.dart';

// ── Backend URL — same as api_service.dart ──────────────────────────
// Change to your ngrok URL when testing on a physical device
const String _backendUrl = 'https://conrad-ruffed-maladroitly.ngrok-free.dev';

class AiSaathiScreen extends StatefulWidget {
  const AiSaathiScreen({super.key});

  @override
  State<AiSaathiScreen> createState() => _AiSaathiScreenState();
}

class _AiSaathiScreenState extends State<AiSaathiScreen>
    with TickerProviderStateMixin {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _isListening = false;
  bool _speechAvailable = false;
  bool _isTyping = false;

  // ── Language state — single source of truth ──────────────────────
  String _selectedLang = 'Konkani'; // 'Konkani' | 'Hindi' | 'English'

  // API language code sent to backend
  String get _apiLang {
    switch (_selectedLang) {
      case 'Hindi':   return 'hindi';
      case 'English': return 'english';
      default:        return 'konkani';
    }
  }

  // TTS locale for the current language
  String get _ttsLocale {
    switch (_selectedLang) {
      case 'Hindi':   return 'hi-IN';
      case 'English': return 'en-IN';
      default:        return 'mr-IN'; // Marathi = closest to Goan Konkani
    }
  }

  // STT locale for mic input
  String get _sttLocale {
    switch (_selectedLang) {
      case 'Hindi':   return 'hi_IN';
      case 'English': return 'en_IN';
      default:        return 'mr_IN';
    }
  }

  // Hint text for text field
  String get _hintText {
    switch (_selectedLang) {
      case 'Hindi':   return 'अपना सवाल यहाँ लिखें...';
      case 'English': return 'Type your question...';
      default:        return 'Tumcho prashna vicharaat...';
    }
  }

  // Mic button label
  String get _micLabel {
    switch (_selectedLang) {
      case 'Hindi':   return 'बोलकर पूछें';
      case 'English': return 'TAP TO SPEAK';
      default:        return 'ULOUN VICHAR';
    }
  }

  // Conversation history for multi-turn context
  final List<Map<String, String>> _history = [];

  // Messages displayed in UI
  final List<_ChatMessage> _messages = [];

  // Suggested chips (updated by API response)
  List<String> _chips = [];

  late AnimationController _micPulse;
  late Animation<double> _micScale;

  @override
  void initState() {
    super.initState();
    _micPulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 800));
    _micScale = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _micPulse, curve: Curves.easeInOut));
    _initSpeech();
    _setTtsLanguage();
    _setInitialChips();
  }

  void _setInitialChips() {
    _chips = _chipsForLang(_selectedLang);
  }

  List<String> _chipsForLang(String lang) {
    switch (lang) {
      case 'Hindi':
        return ['कटाई का सही समय?', 'खाद कब डालें?', 'कीट से बचाव?'];
      case 'English':
        return ['Harvest time?', 'Best fertiliser?', 'Prevent pests?'];
      default: // Konkani
        return ['Harvest kennacha?', 'Khata kitem ghalchem?', 'Keedo upadtana kitem?'];
    }
  }

  Future<void> _initSpeech() async {
    try {
      _speechAvailable = await _speech.initialize(
        onStatus: (s) {
          if (s == 'done' || s == 'notListening') {
            setState(() => _isListening = false);
            _micPulse.stop(); _micPulse.reset();
          }
        },
        onError: (e) {
          setState(() => _isListening = false);
          _micPulse.stop(); _micPulse.reset();
        },
      );
      setState(() {});
    } catch (_) {}
  }

  Future<void> _setTtsLanguage() async {
    await _tts.setLanguage(_ttsLocale);
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
  }

  // ── Language toggle handler ───────────────────────────────────────
  Future<void> _switchLanguage(String lang) async {
    if (lang == _selectedLang) return;
    setState(() {
      _selectedLang = lang;
      _chips = _chipsForLang(lang);
    });
    // Update TTS immediately so next response speaks correctly
    await _tts.stop();
    await _setTtsLanguage();
  }

  // ── Send message to real backend ──────────────────────────────────
  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    final userMsg = text.trim();
    _msgController.clear();

    // Add user message to UI
    setState(() {
      _isTyping = true;
      _messages.add(_ChatMessage(
        text: userMsg, isBot: false,
        time: _currentTime(), lang: _selectedLang,
      ));
    });
    _scrollToBottom();

    // Track in history for multi-turn context
    _history.add({'role': 'user', 'content': userMsg});
    if (_history.length > 12) _history.removeRange(0, 2);

    try {
      final response = await http.post(
        Uri.parse('$_backendUrl/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'message': userMsg,
          'language': _apiLang,           // ← always sends correct language
          'conversation_history': _history,
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final reply = data['reply'] as String? ??
                      data['response'] as String? ??
                      _fallbackResponse(userMsg);
        final suggestions = (data['follow_up_suggestions'] as List?)
            ?.map((e) => e.toString()).toList() ?? _chipsForLang(_selectedLang);

        _history.add({'role': 'assistant', 'content': reply});

        if (mounted) {
          setState(() {
            _isTyping = false;
            _messages.add(_ChatMessage(
              text: reply, isBot: true,
              time: _currentTime(), lang: _selectedLang,
            ));
            _chips = suggestions;
          });
          _scrollToBottom();
          // Speak in the correct language
          await _speakResponse(reply);
        }
      } else {
        _showFallback(userMsg);
      }
    } catch (_) {
      _showFallback(userMsg);
    }
  }

  void _showFallback(String userMsg) {
    if (!mounted) return;
    final reply = _fallbackResponse(userMsg);
    setState(() {
      _isTyping = false;
      _messages.add(_ChatMessage(
        text: reply, isBot: true,
        time: _currentTime(), lang: _selectedLang,
      ));
    });
    _scrollToBottom();
  }

  // ── Speak using correct TTS language ─────────────────────────────
  Future<void> _speakResponse(String text) async {
    await _tts.stop();
    await _tts.setLanguage(_ttsLocale);   // ← re-set before each speak
    await _tts.speak(text);
  }

  // ── Mic toggle ────────────────────────────────────────────────────
  Future<void> _toggleListen() async {
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      _micPulse.stop(); _micPulse.reset();
      return;
    }
    if (!_speechAvailable) {
      UIHelpers.showErrorSnackBar(context, 'Microphone not available');
      return;
    }
    setState(() => _isListening = true);
    _micPulse.repeat(reverse: true);
    await _speech.listen(
      onResult: (result) {
        _msgController.text = result.recognizedWords;
        if (result.finalResult && result.recognizedWords.isNotEmpty) {
          setState(() => _isListening = false);
          _micPulse.stop(); _micPulse.reset();
          _sendMessage(result.recognizedWords);
        }
      },
      localeId: _sttLocale,   // ← correct locale per selected language
    );
  }

  // ── Fallback responses (offline) ─────────────────────────────────
  String _fallbackResponse(String input) {
    final lower = input.toLowerCase();
    switch (_selectedLang) {
      case 'Hindi':
        if (lower.contains('harvest') || lower.contains('kataai') || lower.contains('कटाई'))
          return 'काजू की कटाई का सबसे अच्छा समय मार्च से अप्रैल है। जब काजू का सेब लाल या पीला हो जाए तब तोड़ें। रोज सुबह तोड़ना बेहतर है।';
        if (lower.contains('fertilizer') || lower.contains('khaad') || lower.contains('खाद'))
          return 'जून में पहली बारिश के बाद NPK 15-15-15 खाद डालें। प्रत्येक पेड़ को 250 ग्राम दें। जड़ के पास डालें, तने को न छुएं।';
        return 'आपका सवाल समझ आया। इंटरनेट की समस्या के कारण जवाब नहीं दे पाया। कृपया दोबारा कोशिश करें।';
      case 'English':
        if (lower.contains('harvest'))
          return 'Best harvest time is March to April. Pick cashews when the apple turns red or yellow. Collect daily in the morning for best quality.';
        if (lower.contains('fertilizer') || lower.contains('fertiliser'))
          return 'Apply NPK 15-15-15 after the first monsoon rains in June. Give 250g per tree near the roots. Repeat in September.';
        return 'I understood your question. Could not connect to the server. Please try again.';
      default: // Konkani
        if (lower.contains('harvest') || lower.contains('kaadhani'))
          return 'Kaju kaadhunchi bori vell March to April asa. Kaju bicho lal ani pivlo zata tenner kaadhum. Roz sakaali kaadhum — borem quality milta!';
        if (lower.contains('khata') || lower.contains('fertilizer'))
          return 'June mahinean pehli paaus zata zaunk NPK 15-15-15 khata ghala. Pratiek zhaadak 250g ghalum. Mulak laagot ghala, buta lagona.';
        return 'Tumcho prashna samjlo. Internet connection naa zaunk jawab diunk zalna. Punha try kara!';
    }
  }

  String _currentTime() {
    final now = TimeOfDay.now();
    final h = now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod;
    final m = now.minute.toString().padLeft(2, '0');
    return '$h:$m ${now.period == DayPeriod.am ? 'AM' : 'PM'}';
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _micPulse.dispose();
    _msgController.dispose();
    _scrollController.dispose();
    _speech.stop();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('AI Saathi',
            style: GoogleFonts.manrope(
                fontSize: 20, fontWeight: FontWeight.w800,
                color: AppColors.onSurface)),
        actions: [
          // ── Language toggle ─────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(50),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: ['Konkani', 'Hindi', 'English'].map((lang) {
                  final selected = _selectedLang == lang;
                  return GestureDetector(
                    onTap: () => _switchLanguage(lang),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.surface : Colors.transparent,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Text(lang,
                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            fontWeight: selected
                                ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? AppColors.primary
                                : AppColors.onSurface.withOpacity(0.5),
                          )),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
      body: Column(children: [

        // ── Subtitle ───────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              _selectedLang == 'Konkani'
                  ? 'Tumcho boro vangdi'
                  : _selectedLang == 'Hindi'
                      ? 'आपका स्मार्ट कृषि सहायक'
                      : 'Your smart farming companion',
              style: GoogleFonts.manrope(
                fontSize: 14, fontWeight: FontWeight.w500,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        ),

        // ── Messages ───────────────────────────────────────────────
        Expanded(
          child: _messages.isEmpty
              ? _EmptyState(lang: _selectedLang)
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  itemCount: _messages.length + (_isTyping ? 1 : 0),
                  itemBuilder: (ctx, i) {
                    if (_isTyping && i == _messages.length) {
                      return _TypingIndicator();
                    }
                    return _ChatBubble(
                      message: _messages[i],
                      onListen: (text) => _speakResponse(text),
                    );
                  },
                ),
        ),

        // ── Suggestion chips ───────────────────────────────────────
        if (_chips.isNotEmpty && !_isTyping)
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _chips.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => _sendMessage(_chips[i]),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Text(_chips[i],
                      style: _textStyleForLang(_selectedLang, 13,
                          color: AppColors.onSecondaryContainer)),
                ),
              ),
            ),
          ),

        const SizedBox(height: 12),

        // ── Mic button ────────────────────────────────────────────
        GestureDetector(
          onTap: _toggleListen,
          child: AnimatedBuilder(
            animation: _micScale,
            builder: (_, __) => Transform.scale(
              scale: _micScale.value,
              child: Column(children: [
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isListening
                        ? AppColors.error : AppColors.primary,
                    boxShadow: [BoxShadow(
                      color: (_isListening
                          ? AppColors.error : AppColors.primary)
                          .withOpacity(0.35),
                      blurRadius: 24, spreadRadius: 4,
                    )],
                  ),
                  child: Icon(
                    _isListening ? Icons.mic : Icons.mic_none,
                    color: Colors.white, size: 36),
                ),
                const SizedBox(height: 8),
                Text(
                  _isListening ? 'AIKAT ASTA...' : _micLabel,
                  style: GoogleFonts.manrope(
                      fontSize: 11, fontWeight: FontWeight.w800,
                      letterSpacing: 2, color: AppColors.onBackground),
                ),
                Text(
                  _isListening ? '(Listening...)' : '(Tap to speak)',
                  style: GoogleFonts.manrope(
                      fontSize: 11, color: AppColors.onSurfaceVariant),
                ),
              ]),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // ── Text input ─────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: TextField(
                  controller: _msgController,
                  // ── Use Devanagari-capable font for Hindi ────────
                  style: _selectedLang == 'English'
                      ? GoogleFonts.manrope(fontSize: 14)
                      : const TextStyle(
                          fontSize: 14,
                          fontFamily: 'Roboto'), // Roboto handles Devanagari
                  decoration: InputDecoration(
                    hintText: _hintText,
                    hintStyle: TextStyle(
                        color: AppColors.onSurfaceVariant, fontSize: 14),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                  ),
                  onSubmitted: _sendMessage,
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () => _sendMessage(_msgController.text),
              child: Container(
                width: 48, height: 48,
                decoration: const BoxDecoration(
                    shape: BoxShape.circle, color: AppColors.primary),
                child: const Icon(Icons.send,
                    color: Colors.white, size: 20),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

// ── Helper: pick right text style per language ────────────────────────
TextStyle _textStyleForLang(String lang, double size,
    {Color? color, FontWeight weight = FontWeight.w500}) {
  if (lang == 'English') {
    return GoogleFonts.manrope(
        fontSize: size, fontWeight: weight, color: color);
  }
  // Hindi and Konkani (Devanagari script needs a font that supports it)
  // Roboto / NotoSans are bundled with Flutter and support Devanagari
  return TextStyle(
    fontSize: size, fontWeight: weight, color: color,
    fontFamily: 'Roboto',
    height: 1.5,
  );
}

// ── Message model ─────────────────────────────────────────────────────
class _ChatMessage {
  final String text;
  final bool isBot;
  final String time;
  final String lang;  // language at the time of this message
  _ChatMessage({
    required this.text, required this.isBot,
    required this.time, required this.lang,
  });
}

// ── Chat bubble ───────────────────────────────────────────────────────
class _ChatBubble extends StatelessWidget {
  final _ChatMessage message;
  final Future<void> Function(String) onListen;
  const _ChatBubble({required this.message, required this.onListen});

  @override
  Widget build(BuildContext context) {
    final isBot = message.isBot;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: isBot
            ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          Container(
            constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.8),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isBot
                  ? AppColors.surfaceContainerLowest
                  : AppColors.onBackground,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: Radius.circular(isBot ? 4 : 20),
                bottomRight: Radius.circular(isBot ? 20 : 4),
              ),
              border: isBot
                  ? Border.all(
                      color: AppColors.outlineVariant.withOpacity(0.2))
                  : null,
              boxShadow: [BoxShadow(
                color: AppColors.onBackground.withOpacity(0.05),
                blurRadius: 8,
              )],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Text with correct font per language ────────────
                Text(
                  message.text,
                  style: message.lang == 'English'
                      ? GoogleFonts.manrope(
                          fontSize: 14, height: 1.5,
                          color: isBot
                              ? AppColors.onBackground : Colors.white)
                      : TextStyle(
                          fontSize: 14, height: 1.6,
                          fontFamily: 'Roboto', // supports Devanagari
                          color: isBot
                              ? AppColors.onBackground : Colors.white),
                ),
                if (isBot) ...[
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => onListen(message.text),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                          color: AppColors.tertiary,
                          borderRadius: BorderRadius.circular(50)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.volume_up,
                              color: Colors.white, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            message.lang == 'Konkani'
                                ? 'AIKAT · IKAN'
                                : message.lang == 'Hindi'
                                    ? 'सुनें'
                                    : 'LISTEN',
                            style: GoogleFonts.manrope(
                                fontSize: 11, fontWeight: FontWeight.w700,
                                color: Colors.white, letterSpacing: 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '${isBot ? "AI Saathi" : "You"} • ${message.time}',
              style: GoogleFonts.manrope(
                fontSize: 10, fontWeight: FontWeight.w700,
                letterSpacing: 1,
                color: AppColors.onSurfaceVariant.withOpacity(0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final String lang;
  const _EmptyState({required this.lang});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 64, height: 64,
            decoration: const BoxDecoration(
                color: AppColors.primary, shape: BoxShape.circle),
            child: const Icon(Icons.eco,
                color: Colors.white, size: 32),
          ),
          const SizedBox(height: 16),
          Text('AI Saathi',
              style: GoogleFonts.manrope(
                  fontSize: 20, fontWeight: FontWeight.w800,
                  color: AppColors.onBackground)),
          const SizedBox(height: 8),
          Text(
            lang == 'Konkani'
                ? 'Tumcho Hushar Shetkari Vangdi'
                : lang == 'Hindi'
                    ? 'आपका स्मार्ट कृषि सहायक'
                    : 'Your Smart Farming Partner',
            style: GoogleFonts.manrope(
                fontSize: 14, color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          Text(
            lang == 'Konkani'
                ? 'Prashna vicharaat — Konkani, Hindi\nkinvaa English-ant'
                : lang == 'Hindi'
                    ? 'हिंदी, कोंकणी या अंग्रेजी में\nअपना सवाल पूछें'
                    : 'Ask in Konkani, Hindi,\nor English',
            textAlign: TextAlign.center,
            style: lang == 'English'
                ? GoogleFonts.manrope(
                    fontSize: 14, color: AppColors.onSurfaceVariant)
                : TextStyle(
                    fontSize: 14, color: AppColors.onSurfaceVariant,
                    fontFamily: 'Roboto', height: 1.6),
          ),
        ],
      ),
    );
  }
}

// ── Typing indicator ──────────────────────────────────────────────────
class _TypingIndicator extends StatefulWidget {
  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20), topRight: Radius.circular(20),
            bottomRight: Radius.circular(20), bottomLeft: Radius.circular(4),
          ),
          border: Border.all(
              color: AppColors.outlineVariant.withOpacity(0.2)),
        ),
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) {
              final delay = i / 3;
              final val = ((_ctrl.value - delay) % 1.0 + 1.0) % 1.0;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: 8, height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withOpacity(
                      0.3 + 0.7 * (val < 0.5 ? val * 2 : (1 - val) * 2)),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
