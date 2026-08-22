import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/challenges/challenges_screen.dart';
import '../features/home/home_screen.dart';
import '../features/workout/workout_screen.dart';
import '../features/rank/rank_screen.dart';
import '../features/trainers/trainers_screen.dart';
import '../core/theme/app_colors.dart';
import '../features/workout/widgets/meal_scanner_sheet.dart';
import '../features/workout/widgets/diet_questionnaire_sheet.dart';

final navIndexProvider = StateProvider<int>((ref) => 0);

class MainNavigation extends ConsumerWidget {
  const MainNavigation({super.key});

  static const List<Widget> _screens = [
    HomeScreen(),
    WorkoutScreen(),
    TrainersScreen(),
    ChallengesScreen(),
    RankScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idx = ref.watch(navIndexProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: idx == 5
          ? const _NutritionScreen()
          : IndexedStack(index: idx, children: _screens),
      bottomNavigationBar: _BottomNav(currentIndex: idx),
    );
  }
}

/// Dedicated Nutrition tab screen — links to AI Meal Detector & Diet Plan Generator
class _NutritionScreen extends StatelessWidget {
  const _NutritionScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Nutrition AI',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Scan meals & generate your diet plan.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 28),

              // Meal Scanner Card
              _NutritionCard(
                icon: Icons.camera_alt_rounded,
                title: '📸 AI Meal Scanner',
                subtitle: 'Point camera at your food — AI identifies macros instantly.',
                accentColor: AppColors.green,
                onTap: () => showMealScannerSheet(context),
              ),
              const SizedBox(height: 14),

              // Diet Plan Card
              _NutritionCard(
                icon: Icons.auto_awesome_rounded,
                title: '🥗 AI Diet Plan Generator',
                subtitle: 'Answer a few questions — Gemini builds your custom plan.',
                accentColor: AppColors.blue,
                onTap: () => showDietPlanSheet(context),
              ),
              const SizedBox(height: 28),

              // Quick Stats
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today\'s Nutrition',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _MacroChip(label: 'Calories', value: '—', color: AppColors.gold),
                        _MacroChip(label: 'Protein', value: '—', color: AppColors.blue),
                        _MacroChip(label: 'Carbs', value: '—', color: AppColors.orange),
                        _MacroChip(label: 'Fat', value: '—', color: AppColors.green),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NutritionCard extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Color accentColor;
  final VoidCallback onTap;

  const _NutritionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accentColor.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: accentColor, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textMuted, size: 16),
          ],
        ),
      ),
    );
  }
}

class _MacroChip extends StatelessWidget {
  final String label, value;
  final Color color;

  const _MacroChip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
      ],
    );
  }
}

class _BottomNav extends ConsumerWidget {
  final int currentIndex;
  const _BottomNav({required this.currentIndex});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const items = [
      ('Home',       Icons.home_rounded,              Icons.home_outlined),
      ('Workout',    Icons.accessibility_new_rounded, Icons.accessibility_new_outlined),
      ('Trainers',   Icons.sports_rounded,            Icons.sports_outlined),
      ('Challenges', Icons.bolt_rounded,              Icons.bolt_outlined),
      ('Rank',       Icons.emoji_events_rounded,      Icons.emoji_events_outlined),
      ('Nutrition',  Icons.restaurant_rounded,        Icons.restaurant_outlined),
    ];

    final itemWidth = (MediaQuery.of(context).size.width - 32) / items.length;

    return ClipRRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.8),
            border: const Border(top: BorderSide(color: AppColors.border, width: 0.5)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 60,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: items.asMap().entries.map((e) {
                  final i = e.key;
                  final item = e.value;
                  final selected = i == currentIndex;
                  final accentColor = i == 5 ? AppColors.green : AppColors.blue;
                  return GestureDetector(
                    onTap: () => ref.read(navIndexProvider.notifier).state = i,
                    behavior: HitTestBehavior.opaque,
                    child: SizedBox(
                      width: itemWidth.clamp(44.0, 62.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            selected ? item.$2 : item.$3,
                            color: selected ? accentColor : AppColors.textMuted,
                            size: 22,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.$1,
                            style: TextStyle(
                              color: selected ? accentColor : AppColors.textMuted,
                              fontSize: 9,
                              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
