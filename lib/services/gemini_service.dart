import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  static const String _backendUrl =
      'http://10.0.2.2:8000/chat'; // Ganti jika backend di server lain

  static Future<String> getNaturalResponse(String userMessage) async {
    try {
      final response = await http.post(
        Uri.parse(_backendUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'message': userMessage}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['response'] ?? 'Tidak ada respons dari AI.';
      } else {
        throw Exception(
          'Backend error: \\${response.statusCode} \\${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Gagal menghubungi backend: $e');
    }
  }
}
