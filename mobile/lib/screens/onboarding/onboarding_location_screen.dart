import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../theme/category_style.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/onboarding_chrome.dart';
import '../../widgets/pill_button.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/responsive_form.dart';
import 'onboarding_budget_screen.dart';

class OnboardingLocationScreen extends StatefulWidget {
  final Set<String> interests;

  const OnboardingLocationScreen({super.key, required this.interests});

  @override
  State<OnboardingLocationScreen> createState() => _OnboardingLocationScreenState();
}

class _OnboardingLocationScreenState extends State<OnboardingLocationScreen> {
  final _city = TextEditingController(text: 'Lyon');
  int _radius = 5;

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
                    BackCircleButton(onTap: () => Navigator.of(context).pop()),
                    const SizedBox(height: 26),
                    const StepDots(step: 1),
                    const SizedBox(height: 26),
                    Text('Où veux-tu sortir ?', style: AppText.manrope(size: 26, weight: FontWeight.w800, height: 1.2)),
                    const SizedBox(height: 8),
                    Text(
                      'On te propose des sorties autour de cette zone.',
                      style: TextStyle(fontSize: 14.5, height: 1.5, color: AppColors.inkAlpha(0.6)),
                    ),
                    const SizedBox(height: 26),
                    Text(
                      'VILLE',
                      style: AppText.manrope(
                        size: 12.5,
                        weight: FontWeight.w700,
                        color: AppColors.inkAlpha(0.5),
                        letterSpacing: 0.04,
                      ),
                    ),
                    const SizedBox(height: 8),
                    AppTextField(controller: _city),
                    const SizedBox(height: 18),
                    Text(
                      'RAYON DE RECHERCHE',
                      style: AppText.manrope(
                        size: 12.5,
                        weight: FontWeight.w700,
                        color: AppColors.inkAlpha(0.5),
                        letterSpacing: 0.04,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (final r in kRadii) ...[
                          Expanded(
                            child: PillButton(
                              label: '$r km',
                              selected: _radius == r,
                              onTap: () => setState(() => _radius = r),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              fontSize: 14,
                            ),
                          ),
                          if (r != kRadii.last) const SizedBox(width: 8),
                        ],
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
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => OnboardingBudgetScreen(
                        interests: widget.interests,
                        city: _city.text.trim().isEmpty ? 'Lyon' : _city.text.trim(),
                        radiusKm: _radius,
                      ),
                    ),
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
