import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../providers/meal_scanner_provider.dart';

/// Shows source picker then launches the scanner sheet.
void showMealScannerSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _MealScannerSheet(),
  );
}

class _MealScannerSheet extends ConsumerStatefulWidget {
  const _MealScannerSheet();

  @override
  ConsumerState<_MealScannerSheet> createState() => _MealScannerSheetState();
}

class _MealScannerSheetState extends ConsumerState<_MealScannerSheet> {
  final _picker = ImagePicker();



  @override
  void initState() {
    super.initState();
    // Clear previous result on open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(mealScannerProvider.notifier).clearResult();
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(source: source, imageQuality: 85, maxWidth: 1024);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (mounted) {
        await ref.read(mealScannerProvider.notifier).analyzeImage(bytes);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not pick image: $e'), backgroundColor: AppColors.error));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mealScannerProvider);

    return DraggableScrollableSheet(
      initialChildSize: state.hasResult || state.isLoading ? 0.92 : 0.45,
      maxChildSize: 0.96,
      minChildSize: 0.35,
      builder: (_, scrollCtrl) => Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(children: [
          const SizedBox(height: 12),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
          Expanded(
            child: SingleChildScrollView(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(children: [
                Row(children: [
                  Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.green.withOpacity(0.15), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.camera_alt, color: Colors.green, size: 22)),
                  const SizedBox(width: 12),
                  Text('AI Meal Scanner', style: AppTypography.titleLarge.copyWith(color: Colors.white)),
                ]),
                const SizedBox(height: 6),
                Text('Take a photo or upload a meal image to get instant nutritional info.', style: AppTypography.bodyMedium.copyWith(color: Colors.white54)),
                const SizedBox(height: 20),

                // Image preview
                if (state.imageBytes != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.memory(state.imageBytes!, height: 220, width: double.infinity, fit: BoxFit.cover),
                  ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.95, 0.95)),

                if (state.imageBytes == null)
                  _ImageSourceButtons(onPick: _pickImage)
                else
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(children: [
                      Expanded(child: OutlinedButton.icon(
                        onPressed: () => _pickImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt, size: 16),
                        label: const Text('Retake'),
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.white70, side: const BorderSide(color: Colors.white24), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                      )),
                      const SizedBox(width: 10),
                      Expanded(child: OutlinedButton.icon(
                        onPressed: () => _pickImage(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library, size: 16),
                        label: const Text('Gallery'),
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.white70, side: const BorderSide(color: Colors.white24), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                      )),
                    ]),
                  ),

                const SizedBox(height: 20),

                // Loading
                if (state.isLoading)
                  _LoadingState().animate().fadeIn(),

                // Error
                if (state.error != null)
                  _ErrorState(message: state.error!)
                      .animate().fadeIn(),

                // Result
                if (state.hasResult && !state.isLoading)
                  _NutritionResult(analysis: state.analysis!)
                      .animate().fadeIn(duration: 500.ms).slideY(begin: 0.1),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _ImageSourceButtons extends StatelessWidget {
  final Future<void> Function(ImageSource) onPick;
  const _ImageSourceButtons({required this.onPick});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
        child: _SourceTile(
          icon: Icons.camera_alt_rounded,
          label: 'Take Photo',
          color: AppColors.primary,
          onTap: () => onPick(ImageSource.camera),
        ),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: _SourceTile(
          icon: Icons.photo_library_rounded,
          label: 'From Gallery',
          color: Colors.green,
          onTap: () => onPick(ImageSource.gallery),
        ),
      ),
    ]);
  }
}

class _SourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _SourceTile({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 28),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(children: [
          Icon(icon, color: color, size: 36),
          const SizedBox(height: 10),
          Text(label, style: AppTypography.labelLarge.copyWith(color: Colors.white)),
        ]),
      ),
    ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.9, 0.9));
  }
}

class _LoadingState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: AppColors.cardDark, borderRadius: BorderRadius.circular(20)),
      child: Column(children: [
        const CircularProgressIndicator(color: Colors.green),
        const SizedBox(height: 16),
        Text('Analyzing your meal...', style: AppTypography.bodyLarge.copyWith(color: Colors.white70)),
        const SizedBox(height: 6),
        Text('AI is identifying food items and calculating nutrition', style: AppTypography.bodyMedium.copyWith(color: Colors.white38), textAlign: TextAlign.center),
      ]),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  const _ErrorState({required this.message});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.error.withOpacity(0.3))),
      child: Row(children: [
        const Icon(Icons.error_outline, color: AppColors.error),
        const SizedBox(width: 12),
        Expanded(child: Text(message, style: AppTypography.bodyMedium.copyWith(color: AppColors.error))),
      ]),
    );
  }
}

class _NutritionResult extends StatelessWidget {
  final MealAnalysis analysis;
  const _NutritionResult({required this.analysis});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Header
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Colors.green.withOpacity(0.2), Colors.teal.withOpacity(0.1)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.green.withOpacity(0.3)),
        ),
        child: Row(children: [
          const Icon(Icons.check_circle, color: Colors.green),
          const SizedBox(width: 10),
          Expanded(child: Text('Nutritional Analysis Complete', style: AppTypography.labelLarge.copyWith(color: Colors.green))),
        ]),
      ),

      const SizedBox(height: 16),

      // Calorie spotlight
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.orange.withOpacity(0.3)),
        ),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.local_fire_department, color: Colors.orange, size: 32),
            const SizedBox(width: 8),
            Text('${analysis.totalCalories}', style: AppTypography.headlineLarge.copyWith(color: Colors.white, fontWeight: FontWeight.w900)),
            const SizedBox(width: 4),
            Text('kcal', style: AppTypography.bodyLarge.copyWith(color: Colors.white54)),
          ]),
          Text('Total Calories', style: AppTypography.bodyMedium.copyWith(color: Colors.white54)),
        ]),
      ),

      const SizedBox(height: 12),

      // Macros
      Row(children: [
        Expanded(child: _MacroCard(label: 'Carbs', value: analysis.carbohydratesG, unit: 'g', color: Colors.blue, icon: Icons.grain)),
        const SizedBox(width: 10),
        Expanded(child: _MacroCard(label: 'Protein', value: analysis.proteinG, unit: 'g', color: Colors.purple, icon: Icons.fitness_center)),
        const SizedBox(width: 10),
        Expanded(child: _MacroCard(label: 'Fats', value: analysis.fatsG, unit: 'g', color: Colors.amber, icon: Icons.water_drop)),
      ]),

      const SizedBox(height: 16),

      // Food items
      if (analysis.foodItems.isNotEmpty) ...[
        Text('🍽️ Identified Food Items', style: AppTypography.labelLarge.copyWith(color: Colors.white)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.cardDark, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: analysis.foodItems.asMap().entries.map((e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Container(width: 6, height: 6, decoration: BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
                const SizedBox(width: 10),
                Expanded(child: Text(e.value, style: AppTypography.bodyMedium.copyWith(color: Colors.white70))),
              ]),
            )).toList(),
          ),
        ),
      ],

      // Summary
      if (analysis.summary.isNotEmpty) ...[
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.teal.withOpacity(0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.teal.withOpacity(0.2)),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.info_outline, color: Colors.teal, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(analysis.summary, style: AppTypography.bodyMedium.copyWith(color: Colors.white60, height: 1.5))),
          ]),
        ),
      ],
    ]);
  }
}

class _MacroCard extends StatelessWidget {
  final String label, unit;
  final double value;
  final Color color;
  final IconData icon;
  const _MacroCard({required this.label, required this.value, required this.unit, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 6),
        Text('${value.toStringAsFixed(1)}$unit', style: AppTypography.titleMedium.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
        Text(label, style: AppTypography.bodyMedium.copyWith(color: Colors.white54, fontSize: 11)),
      ]),
    );
  }
}
