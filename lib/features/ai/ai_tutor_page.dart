import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../core/store.dart';
import 'ai_service.dart';

class AiTutorPage extends StatefulWidget {
  final String? initialPrompt;
  const AiTutorPage({super.key, this.initialPrompt});
  @override State<AiTutorPage> createState() => _AiTutorPageState();
}

class _AiTutorPageState extends State<AiTutorPage> {
  final input = TextEditingController();
  final scroll = ScrollController();
  final service = AiService();
  final speech = stt.SpeechToText();
  final tts = FlutterTts();
  final messages = <Map<String, String>>[];
  bool busy = false, speechReady = false, listening = false, speaking = false;
  bool voiceReplies = Store.i.voice;

  @override void initState() { super.initState();
    _initTts();
    final p = widget.initialPrompt;
    if (p != null) WidgetsBinding.instance.addPostFrameCallback((_) { input.text = p; send(); });
  }
  Future<void> _initSpeech() async {
    try {
      speechReady = await speech.initialize(onStatus: (s) { if (mounted) setState(() => listening = s == 'listening'); }, onError: (_) { if (mounted) setState(() => listening = false); });
    } catch (_) { speechReady = false; }
  }
  Future<void> _initTts() async {
    try {
      await tts.setLanguage('ru-RU');
      await tts.setSpeechRate(0.48);
      await tts.setPitch(1.0);
      tts.setStartHandler(() { if (mounted) setState(() => speaking = true); });
      tts.setCompletionHandler(() { if (mounted) setState(() => speaking = false); });
      tts.setCancelHandler(() { if (mounted) setState(() => speaking = false); });
      tts.setErrorHandler((_) { if (mounted) setState(() => speaking = false); });
    } catch (_) {}
  }
  Future<void> toggleListening() async {
    if (!speechReady) await _initSpeech();
    if (!mounted) return;
    if (!speechReady) { _notice('Распознавание речи недоступно. Проверь разрешение микрофона и поддержку речи на устройстве.'); return; }
    if (listening) { await speech.stop(); return; }
    await tts.stop();
    await speech.listen(listenOptions: stt.SpeechListenOptions(localeId: 'ru_RU', listenMode: stt.ListenMode.dictation), onResult: (r) { if (!mounted) return; input.text = r.recognizedWords; input.selection = TextSelection.collapsed(offset: input.text.length); if (r.finalResult && mounted) setState(() {}); });
    if (mounted) setState(() => listening = true);
  }
  Future<void> speak(String text) async { if (!voiceReplies || !Store.i.voice || !mounted) return; await speech.stop(); await tts.stop();
    final plain = text.replaceAll(RegExp(r'[*#`_]'), '');
    await tts.setSpeechRate(Store.i.rate);
    await tts.speak(plain.length > 3900 ? plain.substring(0, 3900) : plain);
  }
  Future<void> send() async {
    final q = input.text.trim();
    if (q.isEmpty || busy) return;
    await speech.stop(); await tts.stop();
    input.clear();
    Store.i.set('questions', Store.i.questions + 1);
    setState(() { messages.add({'role': 'user', 'content': q}); busy = true; });
    _scrollDown();
    try {
      final answer = await service.ask(_history());
      if (!mounted) return;
      setState(() => messages.add({'role': 'assistant', 'content': answer}));
      _scrollDown();
      await speak(answer);
    } catch (e) {
      if (mounted) setState(() => messages.add({'role': 'assistant', 'error': 'true', 'content': 'Не удалось получить ответ.\n\n$e\n\nПроверь маршрут Worker и формат совместимого API.'}));
    } finally { if (mounted) setState(() => busy = false); }
  }
  List<Map<String, String>> _history() {
    final clean = messages.where((m) => m['error'] != 'true').toList();
    final start = clean.length > 20 ? clean.length - 20 : 0;
    return clean.sublist(start);
  }
  void _scrollDown() { WidgetsBinding.instance.addPostFrameCallback((_) { if (scroll.hasClients) scroll.animateTo(scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut); }); }
  void _notice(String s) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s))); }
  @override void dispose() { input.dispose(); scroll.dispose(); speech.stop(); tts.stop(); super.dispose(); }

  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Fluxor AI', style: TextStyle(fontWeight: FontWeight.w800)), Text('Твой персональный наставник', style: TextStyle(fontSize: 11, color: Colors.white54))]), actions: [IconButton(tooltip: voiceReplies ? 'Отключить озвучивание' : 'Включить озвучивание', onPressed: () => setState(() { voiceReplies = !voiceReplies; Store.i.set('voice', voiceReplies); }), icon: Icon(voiceReplies ? Icons.volume_up_rounded : Icons.volume_off_rounded))]),
    body: Column(children: [
      Expanded(child: messages.isEmpty ? _welcome() : ListView.builder(controller: scroll, padding: const EdgeInsets.all(16), itemCount: messages.length + (busy ? 1 : 0), itemBuilder: (c, i) {
        if (i == messages.length) return const Align(alignment: Alignment.centerLeft, child: Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 19, height: 19, child: CircularProgressIndicator(strokeWidth: 2))));
        final m = messages[i], user = m['role'] == 'user';
        return Align(alignment: user ? Alignment.centerRight : Alignment.centerLeft, child: Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14), constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .88), decoration: BoxDecoration(color: user ? const Color(0xFF263B61) : const Color(0xFF171D28), borderRadius: BorderRadius.circular(18)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [SelectableText(m['content']!, style: const TextStyle(height: 1.48)), if (!user) Align(alignment: Alignment.centerRight, child: IconButton(visualDensity: VisualDensity.compact, tooltip: 'Озвучить ответ', onPressed: () => speak(m['content']!), icon: const Icon(Icons.volume_up_rounded, size: 19, color: Color(0xFF9DB8FF))))])));
      })),
      if (listening) const Padding(padding: EdgeInsets.only(bottom: 6), child: Text('Слушаю тебя…', style: TextStyle(color: Color(0xFF9DB8FF), fontSize: 12))),
      SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 12), child: Row(children: [
        IconButton.filledTonal(onPressed: busy ? null : toggleListening, tooltip: listening ? 'Остановить запись' : 'Голосовой ввод', icon: Icon(listening ? Icons.stop_rounded : Icons.mic_none_rounded), style: IconButton.styleFrom(backgroundColor: listening ? const Color(0xFF56333B) : const Color(0xFF202B3E))),
        const SizedBox(width: 7), Expanded(child: TextField(controller: input, minLines: 1, maxLines: 5, textInputAction: TextInputAction.send, onSubmitted: (_) => send(), decoration: InputDecoration(hintText: 'Спроси о чём угодно…', filled: true, fillColor: const Color(0xFF171D28), border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13)))),
        const SizedBox(width: 8), IconButton.filled(onPressed: busy ? null : send, icon: const Icon(Icons.arrow_upward_rounded), style: IconButton.styleFrom(backgroundColor: const Color(0xFF7899DC), foregroundColor: Colors.black)),
      ])))
    ]));

  Widget _welcome() {
    final suggestions = <String>[
      'Объясни дроби',
      'Подготовь к ОГЭ',
      'Научи Python',
      'Проверь мой английский',
    ];

    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 46,
                color: Color(0xFF9DB8FF),
              ),
              const SizedBox(height: 18),
              const Text(
                'С чего начнём?',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'Задай вопрос текстом или нажми на микрофон. '
                'Fluxor объяснит тему, поможет разобраться с задачей '
                'и озвучит ответ.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60, height: 1.5),
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: suggestions.map((suggestion) {
                  return ActionChip(
                    label: Text(suggestion),
                    onPressed: () {
                      input.text = suggestion;
                      send();
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
