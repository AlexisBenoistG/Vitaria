import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

/// Matches the prototype's 46×26 pill toggle with a sliding knob.
class ToggleSwitch extends StatelessWidget {
  final bool value;
  final VoidCallback onTap;

  const ToggleSwitch({super.key, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadius.pillAll,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 46,
        height: 26,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? AppColors.ink : Colors.white,
          borderRadius: AppRadius.pillAll,
          border: value ? null : Border.all(color: AppColors.inkAlpha(0.15)),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 150),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: value ? Colors.white : AppColors.inkAlpha(0.25),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
