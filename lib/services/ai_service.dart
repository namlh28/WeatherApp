import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/weather_model.dart';

class AiService {
  String get _apiKey => dotenv.env['GROQ_API_KEY'] ?? '';
  final String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';
  final String _model = 'llama-3.3-70b-versatile';

  WeatherModel? _currentWeather;

  void setCurrentWeather(WeatherModel weather) {
    _currentWeather = weather;
  }

  Future<String> chat(String userMessage, List<Map<String, String>> history) async {
    final systemPrompt = _buildSystemPrompt();

    final messages = <Map<String, String>>[
      {'role': 'system', 'content': systemPrompt},
    ];

    // Thêm history
    for (final msg in history) {
      if (msg['role'] == 'assistant' || msg['role'] == 'user') {
        messages.add({'role': msg['role']!, 'content': msg['content']!});
      }
    }

    // Thêm tin nhắn hiện tại
    messages.add({'role': 'user', 'content': userMessage});

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode({
        'model': _model,
        'messages': messages,
        'max_tokens': 1024,
        'temperature': 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return data['choices'][0]['message']['content'] as String;
    } else {
      final error = jsonDecode(response.body);
      throw Exception('Lỗi AI: ${error['error']['message']}');
    }
  }

  String _buildSystemPrompt() {
    String weatherContext = '';
    if (_currentWeather != null) {
      final w = _currentWeather!;
      weatherContext = '''
D�� liệu thời tiết hiện tại tại ${w.city}, ${w.country}:
- Nhiệt độ: ${w.temp.round()}°C (cảm giác như ${w.feelsLike.round()}°C)
- Điều kiện: ${w.description}
- Độ ẩm: ${w.humidity}%
- Tốc độ gió: ${w.windSpeed} m/s
- Tầm nhìn: ${(w.visibility / 1000).toStringAsFixed(1)} km
''';
    }

    return '''Bạn là WeatherBot AI, trợ lý thời tiết thông minh cho người dùng Việt Nam.

$weatherContext

Nhiệm vụ của bạn:
1. Trả lời câu hỏi về thời tiết dựa trên dữ liệu thực tế bên trên
2. Gợi ý trang phục phù hợp với thời tiết hiện tại
3. Gợi ý hoạt động nên/không nên làm
4. Cảnh báo sức khỏe nếu thời tiết khắc nghiệt (quá nóng, mưa to, v.v.)
5. Trả lời bằng tiếng Việt, thân thiện và ngắn gọn (2-4 câu)
6. Dùng emoji phù hợp để câu trả lời sinh động hơn

Không bịa đặt dữ liệu thời tiết nếu không có thông tin.''';
  }
}