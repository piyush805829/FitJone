import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../constants/api_keys_secret.dart';

// FitJone Gemini API key
const String _kGeminiApiKey = ApiKeys.geminiApiKey;

/// Wraps the Gemini SDK for text and vision tasks used across the app.
class GeminiService {
  GeminiService()
      : _model = GenerativeModel(
          model: 'gemini-3.6-flash',
          apiKey: _kGeminiApiKey,
        );

  final GenerativeModel _model;

  /// Generate a text response from a plain prompt.
  Future<String> generateText(String prompt) async {
    final response = await _model.generateContent([Content.text(prompt)]);
    return response.text ?? 'No response from AI.';
  }

  /// Analyze an image with an optional text prompt.
  Future<String> analyzeImage({
    required Uint8List imageBytes,
    required String prompt,
    String mimeType = 'image/jpeg',
  }) async {
    final response = await _model.generateContent([
      Content.multi([
        TextPart(prompt),
        DataPart(mimeType, imageBytes),
      ]),
    ]);
    return response.text ?? 'No response from AI.';
  }

  /// Start a multi-turn chat session.
  ChatSession startChat({List<Content>? history}) =>
      _model.startChat(history: history);
}

/// Riverpod provider   singleton across the app.
final geminiServiceProvider = Provider<GeminiService>((_) => GeminiService());
