import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/gemini_service.dart';

/// Holds user answers collected from the questionnaire.
class DietAnswers {
  final String dietaryPreference;
  final List<String> allergies;
  final String fitnessGoal;
  final int mealsPerDay;
  final String weightGoal;

  const DietAnswers({
    required this.dietaryPreference,
    required this.allergies,
    required this.fitnessGoal,
    required this.mealsPerDay,
    required this.weightGoal,
  });
}

class DietPlanState {
  final bool isLoading;
  final String? plan;
  final String? error;

  const DietPlanState({
    this.isLoading = false,
    this.plan,
    this.error,
  });

  DietPlanState copyWith({bool? isLoading, String? plan, String? error}) =>
      DietPlanState(
        isLoading: isLoading ?? this.isLoading,
        plan: plan ?? this.plan,
        error: error,
      );

  bool get hasPlan => plan != null && plan!.isNotEmpty;
}

class DietPlanNotifier extends StateNotifier<DietPlanState> {
  DietPlanNotifier(this._gemini) : super(const DietPlanState());

  final GeminiService _gemini;

  Future<void> generatePlan(DietAnswers answers) async {
    state = const DietPlanState(isLoading: true);

    final allergyText = answers.allergies.isEmpty
        ? 'None'
        : answers.allergies.join(', ');

    final prompt = '''
You are an expert nutritionist and certified dietitian. Create a comprehensive, personalized 7-day diet plan based on this profile:

  Dietary Preference: ${answers.dietaryPreference}
  Allergies / Intolerances: $allergyText
  Fitness Goal: ${answers.fitnessGoal}
  Weight Goal: ${answers.weightGoal}
  Preferred Meals Per Day: ${answers.mealsPerDay}

Provide the following in well-structured markdown:

# ?? Your Personalized 7-Day Diet Plan

## ?? Daily Calorie & Macro Targets
(Show estimated kcal, protein g, carbs g, fats g)

## ??? Day-by-Day Meal Plan
For each of the 7 days list:
- **Breakfast** (with estimated calories)
- **Lunch** (with estimated calories)
- **Dinner** (with estimated calories)
- **Snacks** if applicable (with estimated calories)

## ?? Key Nutrition Tips
(5 practical tips tailored to the goal)

## ? Foods to Avoid

## ?? Optional Supplement Suggestions
(Keep it safe and general)

Make it practical, specific, and encouraging. Use emojis for readability.
''';

    try {
      final plan = await _gemini.generateText(prompt);
      state = DietPlanState(plan: plan);
    } catch (e) {
      state = DietPlanState(error: 'Failed to generate diet plan: $e');
    }
  }

  void clearPlan() => state = const DietPlanState();
}

final dietPlanProvider =
    StateNotifierProvider<DietPlanNotifier, DietPlanState>((ref) {
  final gemini = ref.watch(geminiServiceProvider);
  return DietPlanNotifier(gemini);
});
