import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

/// Sticky bottom bar wrapping an onboarding screen's primary CTA, with the
/// prototype's top divider + padding shared across every onboarding step.
class OnboardingBottomBar extends StatelessWidget {
  final Widget child;
  const OnboardingBottomBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 34),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.inkBorderFaint))),
      child: child,
    );
  }
}

class BackCircleButton extends StatelessWidget {
  final VoidCallback onTap;
  const BackCircleButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.inkBorderSoft)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: const SizedBox(width: 36, height: 36, child: Icon(Icons.chevron_left, size: 20, color: AppColors.ink)),
      ),
    );
  }
}

/// 3-dot onboarding progress indicator. `step` is 0-indexed (0, 1, or 2).
class StepDots extends StatelessWidget {
  final int step;
  const StepDots({super.key, required this.step});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(3, (i) {
        return Padding(
          padding: const EdgeInsets.only(right: 6),
          child: Container(
            width: 26,
            height: 4,
            decoration: BoxDecoration(
              color: i <= step ? AppColors.ink : AppColors.inkAlpha(0.15),
              borderRadius: AppRadius.tinyAll,
            ),
          ),
        );
      }),
    );
  }
}
