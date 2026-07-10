import 'package:flutter/material.dart';
import '../models/activity.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_theme.dart';
import '../theme/category_style.dart';
import 'placeholder_pattern.dart';

class FeedActivityCard extends StatelessWidget {
  final Activity activity;
  final VoidCallback onTap;

  const FeedActivityCard({super.key, required this.activity, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cat = categoryStyleFor(activity.category);
    return Material(
      color: Colors.white,
      borderRadius: AppRadius.cardAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 150,
              width: double.infinity,
              child: Stack(
                children: [
                  PlaceholderPattern(categoryColor: cat.color, lightMix: 0.16, darkMix: 0.08, stripeWidth: 10),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.9), borderRadius: AppRadius.pillAll),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(width: 8, height: 8, decoration: BoxDecoration(color: cat.color, shape: BoxShape.circle)),
                          const SizedBox(width: 6),
                          Text(cat.label, style: AppText.manrope(size: 11.5, weight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(activity.title, style: AppText.manrope(size: 16, weight: FontWeight.w700, height: 1.3)),
                  const SizedBox(height: 6),
                  Text(
                    '${activity.location} · ${_fmtKm(activity.distanceKm)} km · ${activity.duration} · ${priceLabel(activity.price)}',
                    style: TextStyle(fontSize: 13, color: AppColors.inkAlpha(0.55)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ListActivityCard extends StatelessWidget {
  final Activity activity;
  final VoidCallback onTap;

  const ListActivityCard({super.key, required this.activity, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cat = categoryStyleFor(activity.category);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.inkBorderFaint))),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: AppRadius.mdAll,
              child: SizedBox(
                width: 64,
                height: 64,
                child: PlaceholderPattern(categoryColor: cat.color, lightMix: 0.18, darkMix: 0.09, stripeWidth: 6),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.manrope(size: 14.5, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(width: 6, height: 6, decoration: BoxDecoration(color: cat.color, shape: BoxShape.circle)),
                      const SizedBox(width: 5),
                      Text(
                        '${cat.label} · ${_fmtKm(activity.distanceKm)} km',
                        style: TextStyle(fontSize: 12.5, color: AppColors.inkAlpha(0.55)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(priceLabel(activity.price), style: AppText.manrope(size: 13.5, weight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

class BentoActivityCard extends StatelessWidget {
  final Activity activity;
  final VoidCallback onTap;

  const BentoActivityCard({super.key, required this.activity, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cat = categoryStyleFor(activity.category);
    return Material(
      color: Colors.white,
      borderRadius: AppRadius.xlAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 88,
              width: double.infinity,
              color: Color.lerp(Colors.white, cat.color, 0.24),
              padding: const EdgeInsets.all(10),
              alignment: Alignment.bottomLeft,
              child: Text(
                cat.label.toUpperCase(),
                style: AppText.manrope(size: 11, weight: FontWeight.w800, letterSpacing: 0.04),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(activity.title, style: AppText.manrope(size: 13.5, weight: FontWeight.w700, height: 1.3)),
                  const SizedBox(height: 6),
                  Text(
                    '${_fmtKm(activity.distanceKm)} km · ${activity.duration}',
                    style: TextStyle(fontSize: 11.5, color: AppColors.inkAlpha(0.5)),
                  ),
                  const SizedBox(height: 6),
                  Text(priceLabel(activity.price), style: AppText.manrope(size: 12.5, weight: FontWeight.w800, color: AppColors.accent)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _fmtKm(double km) {
  return km % 1 == 0 ? km.toStringAsFixed(0) : km.toStringAsFixed(1);
}
