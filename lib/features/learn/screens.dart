import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/store.dart';
import '../ai/ai_service.dart';
import '../ai/ai_tutor_page.dart';

void open(BuildContext c, Widget page) => Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => page));
void askAi(BuildContext c, String prompt) => open(c, AiTutorPage(initialPrompt: prompt));
Widget _page(String title, List<Widget> children) => Scaffold(appBar: AppBar(title: Text(title)), body: SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: children)));

class CoursesPage extends StatelessWidget {
  const CoursesPage({super.key});
  static const courses = {
    'Математика': ['Дроби', 'Проценты', 'Квадратные уравнения', 'Функции'],
    'Русский язык': ['Орфография', 'Пунктуация', 'Сочинение'],
    'Программирование': ['Основы Python', 'Циклы и функции', 'Алгоритмы'],
    'Английский': ['Времена глаголов', 'Разговорная практика'],
    'Наука': ['Клетка', 'Законы Ньютона', 'Строение атома'],
  };
  @override
  Widget build(BuildContext context) => _page('Каталог курсов', [
    for (final c in courses.entries)
      ExpansionTile(title: Text(c.key), children: [
        for (final t in c.value)
          ListTile(title: Text(t), trailing: const Icon(Icons.chevron_right), onTap: () => askAi(context, 'Проведи урок по теме «$t» (${c.key}): объяснение, примеры и одно задание для проверки.')),
      ]),
  ]);
}

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});
  @override
  State<QuizPage> createState() => _QuizState();
}

class _QuizState extends State<QuizPage> {
  final topic = TextEditingController();
  List<Map<String, dynamic>> qs = [];
  int n = 0, score = 0;
  int? picked;
  bool busy = false;
  String error = '';

  @override
  void dispose() { topic.dispose(); super.dispose(); }

  Future<void> start() async {
    if (topic.text.trim().isEmpty || busy) return;
    setState(() { busy = true; error = ''; });
    try {
      final raw = await AiService().ask([{'role': 'user', 'content': 'Составь 5 вопросов по теме «${topic.text.trim()}».'}],
          systemPrompt: 'Ответь только JSON-массивом без пояснений: [{"q":"вопрос","options":["а","б","в","г"],"answer":0}], где answer — индекс верного варианта.');
      final list = (jsonDecode(raw.substring(raw.indexOf('['), raw.lastIndexOf(']') + 1)) as List).cast<Map<String, dynamic>>();
      final valid = list.where((q) {
        final o = q['options'], a = q['answer'];
        return q['q'] is String && o is List && a is int && a >= 0 && a < o.length;
      }).toList();
      if (valid.isEmpty) throw const FormatException();
      if (mounted) setState(() { qs = valid; n = 0; score = 0; picked = null; });
    } catch (_) {
      if (mounted) setState(() => error = 'Не удалось составить тест. Попробуй ещё раз.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void next() {
    if (n + 1 == qs.length) {
      final s = Store.i;
      s.set('tests', s.tests + 1);
      s.set('correct', s.correct + score);
      s.set('total', s.total + qs.length);
    }
    setState(() { n++; picked = null; });
  }

  @override
  Widget build(BuildContext context) {
    if (qs.isEmpty) {
      return _page('Практика и тесты', [
        TextField(controller: topic, decoration: const InputDecoration(labelText: 'Тема теста'), onSubmitted: (_) => start()),
        const SizedBox(height: 16),
        FilledButton(onPressed: busy ? null : start, child: Text(busy ? 'Составляю…' : 'Начать')),
        if (error.isNotEmpty) Text(error),
      ]);
    }
    if (n >= qs.length) {
      return _page('Результат', [
        Text('$score из ${qs.length}', style: const TextStyle(fontSize: 32)),
        FilledButton(onPressed: () => setState(() => qs = []), child: const Text('Новый тест')),
      ]);
    }
    final q = qs[n], options = q['options'] as List;
    return _page('Вопрос ${n + 1} из ${qs.length}', [
      Text(q['q'] as String, style: const TextStyle(fontSize: 19)),
      for (var k = 0; k < options.length; k++)
        Card(
          color: picked == null ? null : k == q['answer'] ? Colors.green.shade900 : k == picked ? Colors.red.shade900 : null,
          child: ListTile(title: Text('${options[k]}'), onTap: picked != null ? null : () => setState(() { picked = k; if (k == q['answer']) score++; })),
        ),
      if (picked != null) FilledButton(onPressed: next, child: const Text('Дальше')),
    ]);
  }
}

class PhotoPage extends StatefulWidget {
  const PhotoPage({super.key});
  @override
  State<PhotoPage> createState() => _PhotoState();
}

class _PhotoState extends State<PhotoPage> {
  String result = '';
  bool busy = false;
  Future<void> pick(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 80);
      if (file == null || !mounted) return;
      setState(() { busy = true; result = ''; });
      final answer = await AiService().askImage(await file.readAsBytes());
      if (mounted) setState(() => result = answer);
    } catch (e) {
      if (mounted) setState(() => result = 'Не удалось разобрать фото. Возможно, модель на Worker не принимает изображения.\n\n$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
  @override
  Widget build(BuildContext context) => _page('Разбор по фото', [
    FilledButton.icon(onPressed: busy ? null : () => pick(ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text('Сфотографировать')),
    OutlinedButton.icon(onPressed: busy ? null : () => pick(ImageSource.gallery), icon: const Icon(Icons.photo), label: const Text('Из галереи')),
    const SizedBox(height: 16),
    if (busy) const Center(child: CircularProgressIndicator()),
    SelectableText(result),
  ]);
}

class GoalsPage extends StatelessWidget {
  const GoalsPage({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: Store.i, builder: (context, _) => _page('Мои цели', [
    for (final g in ['Сдать ОГЭ', 'Сдать ЕГЭ', 'Подтянуть школьные предметы', 'Научиться программировать', 'Выучить английский'])
      ListTile(title: Text(g), trailing: Store.i.goal == g ? const Icon(Icons.check) : null, onTap: () => Store.i.set('goal', g)),
  ]));
}

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = Store.i;
    return _page('Прогресс', [
      ListTile(title: const Text('Вопросов наставнику'), trailing: Text('${s.questions}')),
      ListTile(title: const Text('Пройдено тестов'), trailing: Text('${s.tests}')),
      ListTile(title: const Text('Верных ответов'), trailing: Text(s.total == 0 ? '—' : '${(s.correct * 100 / s.total).round()}%')),
    ]);
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: Store.i, builder: (context, _) => _page('Настройки', [
    TextFormField(initialValue: Store.i.name, decoration: const InputDecoration(labelText: 'Имя'), onChanged: (v) => Store.i.set('name', v)),
    SwitchListTile(title: const Text('Озвучивать ответы'), value: Store.i.voice, onChanged: (v) => Store.i.set('voice', v)),
    const Text('Скорость речи'),
    Slider(min: 0.25, max: 0.75, value: Store.i.rate, onChanged: (v) => Store.i.set('rate', v)),
  ]));
}
