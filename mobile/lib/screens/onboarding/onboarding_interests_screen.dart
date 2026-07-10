import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_theme.dart';
import '../../theme/category_style.dart';
import '../../widgets/onboarding_chrome.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/responsive_form.dart';
import 'onboarding_location_screen.dart';

class OnboardingInterestsScreen extends StatefulWidget {
  const OnboardingInterestsScreen({super.key});

  @override
  State<OnboardingInterestsScreen> createState() => _OnboardingInterestsScreenState();
}

class _OnboardingInterestsScreenState extends State<OnboardingInterestsScreen> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                child: ResponsiveFormWidth(
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const StepDots(step: 0),
                    const SizedBox(height: 26),
                    Text(
                      "Qu'est-ce qui te fait vibrer ?",
                      style: AppText.manrope(size: 26, weight: FontWeight.w800, height: 1.2),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Choisis un ou plusieurs univers. Tu pourras changer d'avis plus tard.",
                      style: TextStyle(fontSize: 14.5, height: 1.5, color: AppColors.inkAlpha(0.6)),
                    ),
                    const SizedBox(height: 26),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.35,
                      children: [
                        for (final cat in kCategories)
                          _InterestCard(
                            category: cat,
                            selected: _selected.contains(cat.id),
                            onTap: () => setState(() {
                              _selected.contains(cat.id) ? _selected.remove(cat.id) : _selected.add(cat.id);
                            }),
                          ),
                      ],
                    ),
                  ],
                  ),
                ),
              ),
            ),
            OnboardingBottomBar(
              child: ResponsiveFormWidth(
                child: PrimaryButton(
                  label: 'Continuer',
                  onPressed: _selected.isEmpty
                      ? null
                      : () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => OnboardingLocationScreen(interests: _selected)),
                          ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InterestCard extends StatelessWidget {
  final CategoryStyle category;
  final bool selected;
  final VoidCallback onTap;

  const _InterestCard({required this.category, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.ink : Colors.white,
      borderRadius: AppRadius.xlAll,
      child: InkWell(
        borderRadius: AppRadius.xlAll,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          decoration: BoxDecoration(
            borderRadius: AppRadius.xlAll,
            border: Border.all(color: selected ? AppColors.ink : AppColors.inkBorderFainter, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(width: 14, height: 14, decoration: BoxDecoration(color: category.color, shape: BoxShape.circle)),
              Text(
                category.label,
                style: AppText.manrope(size: 15.5, weight: FontWeight.w700, color: selected ? Colors.white : AppColors.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
