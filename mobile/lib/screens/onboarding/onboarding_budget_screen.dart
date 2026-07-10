import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_theme.dart';
import '../../theme/category_style.dart';
import '../../widgets/notifications/app_notification.dart';
import '../../widgets/onboarding_chrome.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/responsive_form.dart';

class OnboardingBudgetScreen extends StatefulWidget {
  final Set<String> interests;
  final String city;
  final int radiusKm;

  const OnboardingBudgetScreen({super.key, required this.interests, required this.city, required this.radiusKm});

  @override
  State<OnboardingBudgetScreen> createState() => _OnboardingBudgetScreenState();
}

class _OnboardingBudgetScreenState extends State<OnboardingBudgetScreen> {
  String? _budget;
  bool _loading = false;

  Future<void> _finish() async {
    setState(() => _loading = true);
    try {
      await context.read<AppState>().updatePreferences(
            interests: widget.interests.toList(),
            city: widget.city,
            radiusKm: widget.radiusKm,
            budget: _budget ?? 'illimite',
            onboardingCompleted: true,
          );
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (mounted) {
        context.read<AppNotifier>().reportError(e, title: 'Impossible de finaliser ton profil');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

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
                    const StepDots(step: 2),
                    const SizedBox(height: 26),
                    Text('Quel est ton budget ?', style: AppText.manrope(size: 26, weight: FontWeight.w800, height: 1.2)),
                    const SizedBox(height: 8),
                    Text(
                      'On adaptera les suggestions en conséquence.',
                      style: TextStyle(fontSize: 14.5, height: 1.5, color: AppColors.inkAlpha(0.6)),
                    ),
                    const SizedBox(height: 26),
                    Column(
                      children: [
                        for (final b in kBudgets) ...[
                          _BudgetRow(
                            budget: b,
                            selected: _budget == b.id,
                            onTap: () => setState(() => _budget = b.id),
                          ),
                          if (b != kBudgets.last) const SizedBox(height: 10),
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
                  label: 'Voir mes recommandations',
                  onPressed: _budget == null ? null : _finish,
                  loading: _loading,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetRow extends StatelessWidget {
  final BudgetStyle budget;
  final bool selected;
  final VoidCallback onTap;

  const _BudgetRow({required this.budget, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.ink : Colors.white,
      borderRadius: AppRadius.lgAll,
      child: InkWell(
        borderRadius: AppRadius.lgAll,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: selected ? AppColors.ink : AppColors.inkBorderFainter, width: 2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                budget.label,
                style: AppText.manrope(size: 15.5, weight: FontWeight.w700, color: selected ? Colors.white : AppColors.ink),
              ),
              Text(
                budget.sub,
                style: TextStyle(fontSize: 13.5, color: selected ? Colors.white.withValues(alpha: 0.7) : AppColors.inkAlpha(0.5)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
