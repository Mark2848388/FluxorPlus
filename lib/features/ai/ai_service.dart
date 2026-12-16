import 'dart:convert';
import 'package:http/http.dart' as http;

class AiService {
  static const endpoint = String.fromEnvironment('AI_API_URL', defaultValue: 'https://throbbing-grass-315c.claudebote8.workers.dev/v1/chat/completions');
  static const model = String.fromEnvironment('AI_MODEL', defaultValue: 'gpt-oss-120b');
  static const token = String.fromEnvironment('AI_API_TOKEN');

  static const _defaultPrompt = 'Ты — Fluxor AI, внимательный универсальный ИИ-наставник. Объясняй понятно, структурированно и с примерами. Не просто выдавай ответ: помогай понять ход решения. Подстраивай глубину под ученика. Если вопрос учебный, сначала выясни исходный уровень по контексту и объясняй пошагово.';
  static const visionModel = String.fromEnvironment('AI_VISION_MODEL', defaultValue: model);

  Future<String> askImage(List<int> bytes) => _post(visionModel, [
    {'role': 'user', 'content': [
      {'type': 'text', 'text': 'Разбери задание на фото пошагово, на русском. Если изображения не видно, так и скажи.'},
      {'type': 'image_url', 'image_url': {'url': 'data:image/jpeg;base64,${base64Encode(bytes)}'}},
    ]},
  ]);

  Future<String> ask(List<Map<String, String>> history, {String? systemPrompt}) async {
    return _post(model, <Map<String, String>>[
      {'role': 'system', 'content': systemPrompt ?? _defaultPrompt},
      ...history,
    ]);
  }

  Future<String> _post(String useModel, List<Object> messages) async {
    final uri = Uri.tryParse(endpoint);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) throw Exception('Некорректный адрес AI_API_URL.');
    final headers = <String, String>{'Content-Type': 'application/json', 'Accept': 'application/json'};
    if (token.isNotEmpty) headers['Authorization'] = 'Bearer $token';
    final response = await http.post(uri, headers: headers, body: jsonEncode({'model': useModel, 'messages': messages, 'temperature': 0.65, 'stream': false})).timeout(const Duration(seconds: 75));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final raw = utf8.decode(response.bodyBytes, allowMalformed: true);
      final body = raw.length > 700 ? raw.substring(0, 700) : raw;
      throw Exception('Worker ответил HTTP ${response.statusCode}: $body');
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! Map<String, dynamic>) throw Exception('Worker вернул неожиданный формат JSON.');
    final choices = data['choices'];
    if (choices is List && choices.isNotEmpty) {
      final message = choices.first is Map ? choices.first['message'] : null;
      final content = message is Map ? message['content'] : null;
      if (content is String && content.trim().isNotEmpty) return content.trim();
      if (content is List) {
        final text = content.whereType<Map>().map((e) => e['text'] ?? '').join('\n').trim();
        if (text.isNotEmpty) return text;
      }
    }
    throw Exception('В ответе Worker не найден текст choices[0].message.content. Проверь маршрут и формат API.');
  }
}
