import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../providers/diet_plan_provider.dart';

/// Opens the multi-step diet questionnaire and then shows the result.
void showDietPlanSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _DietQuestionnaireSheet(),
  );
}

class _DietQuestionnaireSheet extends ConsumerStatefulWidget {
  const _DietQuestionnaireSheet();

  @override
  ConsumerState<_DietQuestionnaireSheet> createState() =>
      _DietQuestionnaireSheetState();
}

class _DietQuestionnaireSheetState
    extends ConsumerState<_DietQuestionnaireSheet> {
  int _step = 0;
  String _dietaryPreference = 'Non-Vegetarian';
  final List<String> _allergies = [];
  String _fitnessGoal = 'Build Muscle';
  int _mealsPerDay = 3;
  String _weightGoal = 'Maintain Weight';

  static const _dietPrefs = [
    'Non-Vegetarian',
    'Vegetarian',
    'Vegan',
    'Keto',
    'Paleo',
    'Mediterranean',
  ];
  static const _allergyOptions = [
    'Nuts',
    'Dairy',
    'Gluten',
    'Seafood',
    'Eggs',
    'Soy',
  ];
  static const _fitnessGoals = [
    'Build Muscle',
    'Lose Weight',
    'Maintain Weight',
    'Athletic Performance',
    'Improve Endurance',
  ];
  static const _weightGoals = [
    'Lose Weight (Aggressive)',
    'Lose Weight (Gradual)',
    'Maintain Weight',
    'Gain Weight (Lean)',
    'Gain Weight (Bulk)',
  ];

  void _next() => setState(() => _step++);
  void _back() => setState(() => _step--);

  void _generate() {
    final answers = DietAnswers(
      dietaryPreference: _dietaryPreference,
      allergies: List.from(_allergies),
      fitnessGoal: _fitnessGoal,
      mealsPerDay: _mealsPerDay,
      weightGoal: _weightGoal,
    );
    ref.read(dietPlanProvider.notifier).generatePlan(answers);
    setState(() => _step = 4); // result step
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dietPlanProvider);
    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      maxChildSize: 0.96,
      minChildSize: 0.5,
      builder: (_, scrollCtrl) => Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(children: [
          const SizedBox(height: 12),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          _buildStepIndicator(),
          Expanded(
            child: SingleChildScrollView(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: _step == 4
                  ? _buildResult(state)
                  : _buildCurrentStep(),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildStepIndicator() {
    if (_step == 4) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Step ${_step + 1} of 4', style: AppTypography.bodyMedium.copyWith(color: Colors.white54)),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: (_step + 1) / 4,
          backgroundColor: Colors.white12,
          color: AppColors.primary,
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
      ]),
    );
  }

  Widget _buildCurrentStep() {
    switch (_step) {
      case 0:
        return _buildChoiceStep(
          title: '🥗 Dietary Preference',
          subtitle: 'What type of diet do you follow?',
          options: _dietPrefs,
          selected: _dietaryPreference,
          onSelect: (v) => setState(() => _dietaryPreference = v),
          onNext: _next,
        );
      case 1:
        return _buildAllergyStep();
      case 2:
        return _buildChoiceStep(
          title: '🎯 Fitness Goal',
          subtitle: 'What is your primary fitness goal?',
          options: _fitnessGoals,
          selected: _fitnessGoal,
          onSelect: (v) => setState(() => _fitnessGoal = v),
          onNext: _next,
          onBack: _back,
        );
      case 3:
        return _buildFinalStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildChoiceStep({
    required String title,
    required String subtitle,
    required List<String> options,
    required String selected,
    required void Function(String) onSelect,
    required VoidCallback onNext,
    VoidCallback? onBack,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: AppTypography.titleLarge.copyWith(color: Colors.white)).animate().fadeIn(),
      const SizedBox(height: 4),
      Text(subtitle, style: AppTypography.bodyMedium.copyWith(color: Colors.white60)),
      const SizedBox(height: 20),
      ...options.asMap().entries.map((e) {
        final isSelected = e.value == selected;
        return GestureDetector(
          onTap: () => onSelect(e.value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary.withOpacity(0.15) : AppColors.cardDark,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: isSelected ? AppColors.primary : Colors.white12),
            ),
            child: Row(children: [
              Icon(isSelected ? Icons.check_circle : Icons.radio_button_unchecked, color: isSelected ? AppColors.primary : Colors.white38, size: 20),
              const SizedBox(width: 12),
              Text(e.value, style: AppTypography.bodyLarge.copyWith(color: isSelected ? Colors.white : Colors.white70)),
            ]),
          ),
        ).animate(delay: (e.key * 50).ms).fadeIn(duration: 250.ms).slideX(begin: 0.05);
      }),
      const SizedBox(height: 24),
      _NavButtons(onNext: onNext, onBack: onBack),
    ]);
  }

  Widget _buildAllergyStep() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('⚠️ Allergies & Intolerances', style: AppTypography.titleLarge.copyWith(color: Colors.white)).animate().fadeIn(),
      const SizedBox(height: 4),
      Text('Select all that apply (skip if none)', style: AppTypography.bodyMedium.copyWith(color: Colors.white60)),
      const SizedBox(height: 20),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: _allergyOptions.map((a) {
          final selected = _allergies.contains(a);
          return GestureDetector(
            onTap: () => setState(() => selected ? _allergies.remove(a) : _allergies.add(a)),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? AppColors.secondary.withOpacity(0.15) : AppColors.cardDark,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: selected ? AppColors.secondary : Colors.white12),
              ),
              child: Text(a, style: AppTypography.bodyMedium.copyWith(color: selected ? AppColors.secondary : Colors.white70)),
            ),
          );
        }).toList(),
      ),
      const SizedBox(height: 24),
      _NavButtons(onNext: _next, onBack: _back),
    ]);
  }

  Widget _buildFinalStep() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('📋 Final Details', style: AppTypography.titleLarge.copyWith(color: Colors.white)).animate().fadeIn(),
      const SizedBox(height: 20),
      Text('Weight Goal', style: AppTypography.labelLarge.copyWith(color: Colors.white70)),
      const SizedBox(height: 10),
      ..._weightGoals.map((w) {
        final isSelected = w == _weightGoal;
        return GestureDetector(
          onTap: () => setState(() => _weightGoal = w),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary.withOpacity(0.15) : AppColors.cardDark,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isSelected ? AppColors.primary : Colors.white12),
            ),
            child: Row(children: [
              Icon(isSelected ? Icons.check_circle : Icons.radio_button_unchecked, color: isSelected ? AppColors.primary : Colors.white38, size: 18),
              const SizedBox(width: 12),
              Text(w, style: AppTypography.bodyMedium.copyWith(color: isSelected ? Colors.white : Colors.white70)),
            ]),
          ),
        );
      }),
      const SizedBox(height: 20),
      Text('Meals Per Day: $_mealsPerDay', style: AppTypography.labelLarge.copyWith(color: Colors.white70)),
      Slider(
        value: _mealsPerDay.toDouble(),
        min: 2,
        max: 6,
        divisions: 4,
        activeColor: AppColors.primary,
        inactiveColor: Colors.white12,
        label: '$_mealsPerDay meals',
        onChanged: (v) => setState(() => _mealsPerDay = v.round()),
      ),
      const SizedBox(height: 24),
      _NavButtons(onNext: _generate, onBack: _back, nextLabel: '✨ Generate My Plan'),
    ]);
  }

  Widget _buildResult(DietPlanState state) {
    if (state.isLoading) {
      return SizedBox(
        height: 400,
        child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 20),
          Text('Crafting your personalized plan...', style: AppTypography.bodyLarge.copyWith(color: Colors.white70)),
        ])),
      ).animate().fadeIn();
    }
    if (state.error != null) {
      return Center(child: Column(children: [
        const Icon(Icons.error_outline, color: AppColors.secondary, size: 48),
        const SizedBox(height: 12),
        Text(state.error!, style: AppTypography.bodyMedium.copyWith(color: AppColors.secondary), textAlign: TextAlign.center),
      ]));
    }
    if (state.hasPlan) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [AppColors.primary.withOpacity(0.2), AppColors.primary.withOpacity(0.05)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary.withOpacity(0.3)),
          ),
          child: Row(children: [
            const Icon(Icons.auto_awesome, color: AppColors.primary),
            const SizedBox(width: 10),
            Text('Your AI Diet Plan is Ready!', style: AppTypography.labelLarge.copyWith(color: AppColors.primary)),
          ]),
        ).animate().fadeIn(duration: 500.ms),
        const SizedBox(height: 16),
        MarkdownBody(
          data: state.plan!,
          styleSheet: MarkdownStyleSheet(
            h1: AppTypography.titleLarge.copyWith(color: Colors.white),
            h2: AppTypography.titleMedium.copyWith(color: AppColors.primary),
            h3: AppTypography.labelLarge.copyWith(color: Colors.white70),
            p: AppTypography.bodyMedium.copyWith(color: Colors.white70, height: 1.6),
            listBullet: AppTypography.bodyMedium.copyWith(color: AppColors.primary),
            strong: AppTypography.labelLarge.copyWith(color: Colors.white),
            blockquoteDecoration: BoxDecoration(color: AppColors.cardDark, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.primary.withOpacity(0.3))),
          ),
        ).animate().fadeIn(duration: 600.ms),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              ref.read(dietPlanProvider.notifier).clearPlan();
              setState(() => _step = 0);
            },
            icon: const Icon(Icons.refresh, color: AppColors.primary),
            label: Text('Generate Another Plan', style: TextStyle(color: AppColors.primary)),
            style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.primary), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          ),
        ),
      ]);
    }
    return const SizedBox.shrink();
  }
}

class _NavButtons extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final String? nextLabel;
  const _NavButtons({required this.onNext, this.onBack, this.nextLabel});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      if (onBack != null) ...[
        Expanded(
          child: OutlinedButton(
            onPressed: onBack,
            style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white24), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: Text('Back', style: TextStyle(color: Colors.white60)),
          ),
        ),
        const SizedBox(width: 12),
      ],
      Expanded(
        flex: 2,
        child: ElevatedButton(
          onPressed: onNext,
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: Text(nextLabel ?? 'Continue'),
        ),
      ),
    ]);
  }
}
