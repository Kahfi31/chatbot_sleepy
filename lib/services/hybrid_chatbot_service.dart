import 'dart:math';
import 'gemini_service.dart';

class HybridChatbotService {
  static Future<Map<String, dynamic>> generateResponse(
    String userMessage,
  ) async {
    try {
      // Selalu gunakan Gemini AI
      String aiResponse = await GeminiService.getNaturalResponse(userMessage);

      return {'response': aiResponse, 'source': "Gemini AI"};
    } catch (e) {
      // Jika Gemini gagal, gunakan fallback response
      String fallbackResponse = await GeminiService.getNaturalResponse(
        userMessage,
      );
      return {'response': fallbackResponse, 'source': "Fallback Response"};
    }
  }

  // Simulasi typing yang lebih natural
  static Future<void> simulateTyping(String message) async {
    // Semakin panjang message, semakin lama typing
    int baseDelay = 500;
    int lengthDelay = message.length * 10;
    int randomDelay = Random().nextInt(1000);

    await Future.delayed(
      Duration(milliseconds: baseDelay + lengthDelay + randomDelay),
    );
  }
}
