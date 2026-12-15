// lib/services/ai_service.dart
// Cloud AI through Firebase AI Logic (Gemini Developer API).
// No API key goes in your code — Firebase handles it, so nothing secret
// ends up in GitHub.
import 'package:firebase_ai/firebase_ai.dart';

class AiService {
  // If your lab slides name a different model, change it here.
  final GenerativeModel _model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-3.5-flash-lite',
    systemInstruction: Content.system(
      'You are a friendly hotel booking assistant for a student app in '
      'Kota Samarahan and Kuching, Sarawak. Keep answers under 120 words.',
    ),
  );

  Future<String> ask(String question) async {
    try {
      final response = await _model.generateContent([Content.text(question)]);
      return response.text ?? 'No answer received.';
    } catch (e) {
      return 'AI error: $e';
    }
  }
}
