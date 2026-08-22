import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/gemini_service.dart';

class MealAnalysis {
  final List<String> foodItems;
  final int totalCalories;
  final double carbohydratesG;
  final double proteinG;
  final double fatsG;
  final String summary;

  const MealAnalysis({
    required this.foodItems,
    required this.totalCalories,
    required this.carbohydratesG,
    required this.proteinG,
    required this.fatsG,
    required this.summary,
  });

  factory MealAnalysis.fromJson(Map<String, dynamic> json) => MealAnalysis(
        foodItems: List<String>.from(json['food_items'] as List? ?? []),
        totalCalories: (json['total_calories'] as num?)?.toInt() ?? 0,
        carbohydratesG: (json['carbohydrates_g'] as num?)?.toDouble() ?? 0,
        proteinG: (json['protein_g'] as num?)?.toDouble() ?? 0,
        fatsG: (json['fats_g'] as num?)?.toDouble() ?? 0,
        summary: json['summary'] as String? ?? '',
      );

  /// Fallback when JSON parsing fails   extract from raw text.
  factory MealAnalysis.fallback(String rawText) => MealAnalysis(
        foodItems: ['Unable to identify individual items'],
        totalCalories: 0,
        carbohydratesG: 0,
        proteinG: 0,
        fatsG: 0,
        summary: rawText,
      );
}

class MealScannerState {
  final bool isLoading;
  final MealAnalysis? analysis;
  final String? error;
  final Uint8List? imageBytes;

  const MealScannerState({
    this.isLoading = false,
    this.analysis,
    this.error,
    this.imageBytes,
  });

  MealScannerState copyWith({
    bool? isLoading,
    MealAnalysis? analysis,
    String? error,
    Uint8List? imageBytes,
  }) =>
      MealScannerState(
        isLoading: isLoading ?? this.isLoading,
        analysis: analysis ?? this.analysis,
        error: error,
        imageBytes: imageBytes ?? this.imageBytes,
      );

  bool get hasResult => analysis != null;
}

class MealScannerNotifier extends StateNotifier<MealScannerState> {
  MealScannerNotifier(this._gemini) : super(const MealScannerState());

  final GeminiService _gemini;

  Future<void> analyzeImage(Uint8List imageBytes) async {
    state = MealScannerState(isLoading: true, imageBytes: imageBytes);

    const prompt = '''
You are a professional nutritionist and food scientist with expert knowledge in calorie estimation.
Carefully analyze this meal image and identify every food item visible on the plate.

Respond ONLY with a valid JSON object in this exact format (no markdown, no extra text):
{
  "food_items": ["list all identified food items"],
  "total_calories": <estimated total calories as integer>,
  "carbohydrates_g": <total carbohydrates in grams as number>,
  "protein_g": <total protein in grams as number>,
  "fats_g": <total fats in grams as number>,
  "summary": "A brief 1-2 sentence description of the meal and its nutritional profile."
}

Be accurate and conservative with calorie estimates. If unsure, provide a reasonable range average.
''';

    try {
      final rawResponse = await _gemini.analyzeImage(
        imageBytes: imageBytes,
        prompt: prompt,
      );

      // Strip possible markdown code fences
      final cleaned = rawResponse
          .replaceAll(RegExp(r'```json\s*'), '')
          .replaceAll(RegExp(r'```\s*'), '')
          .trim();

      try {
        final json = jsonDecode(cleaned) as Map<String, dynamic>;
        state = MealScannerState(
          analysis: MealAnalysis.fromJson(json),
          imageBytes: imageBytes,
        );
      } catch (_) {
        state = MealScannerState(
          analysis: MealAnalysis.fallback(rawResponse),
          imageBytes: imageBytes,
        );
      }
    } catch (e) {
      state = MealScannerState(
        error: 'Could not analyze image: $e',
        imageBytes: imageBytes,
      );
    }
  }

  void clearResult() => state = const MealScannerState();
}

final mealScannerProvider =
    StateNotifierProvider<MealScannerNotifier, MealScannerState>((ref) {
  final gemini = ref.watch(geminiServiceProvider);
  return MealScannerNotifier(gemini);
});
