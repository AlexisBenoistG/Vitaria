import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_theme.dart';
import '../../theme/category_style.dart';
import '../../theme/date_labels.dart';
import '../../widgets/pill_button.dart';
import '../../widgets/primary_button.dart';

class SearchFilters {
  final String budget;
  final int radiusKm;
  final int? dateOffset;

  const SearchFilters({required this.budget, required this.radiusKm, required this.dateOffset});

  SearchFilters copyWith({String? budget, int? radiusKm, int? dateOffset, bool clearDate = false}) {
    return SearchFilters(
      budget: budget ?? this.budget,
      radiusKm: radiusKm ?? this.radiusKm,
      dateOffset: clearDate ? null : (dateOffset ?? this.dateOffset),
    );
  }
}

Future<SearchFilters?> showFilterSheet(BuildContext context, SearchFilters initial) {
  var filters = initial;
  return showModalBottomSheet<SearchFilters>(
    context: context,
    backgroundColor: AppColors.background,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(24, 20, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(color: AppColors.inkAlpha(0.2), borderRadius: AppRadius.tinyAll),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Filtres', style: AppText.manrope(size: 17, weight: FontWeight.w800)),
                  const SizedBox(height: 18),
                  Text('BUDGET', style: AppText.manrope(size: 12, weight: FontWeight.w700, color: AppColors.inkAlpha(0.5), letterSpacing: 0.04)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final b in kBudgets)
                        PillButton(
                          label: b.label,
                          selected: filters.budget == b.id,
                          onTap: () => setModalState(() => filters = filters.copyWith(budget: b.id)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text('DATE', style: AppText.manrope(size: 12, weight: FontWeight.w700, color: AppColors.inkAlpha(0.5), letterSpacing: 0.04)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 56,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        PillButton(
                          label: 'Tous les jours',
                          selected: filters.dateOffset == null,
                          onTap: () => setModalState(() => filters = filters.copyWith(clearDate: true)),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          fontSize: 12.5,
                        ),
                        const SizedBox(width: 8),
                        for (var i = 0; i < 14; i++) ...[
                          _DateChip(
                            offset: i,
                            selected: filters.dateOffset == i,
                            onTap: () => setModalState(() => filters = filters.copyWith(dateOffset: i)),
                          ),
                          if (i != 13) const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('DISTANCE MAX', style: AppText.manrope(size: 12, weight: FontWeight.w700, color: AppColors.inkAlpha(0.5), letterSpacing: 0.04)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final r in kRadii) ...[
                        Expanded(
                          child: PillButton(
                            label: '$r km',
                            selected: filters.radiusKm == r,
                            onTap: () => setModalState(() => filters = filters.copyWith(radiusKm: r)),
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            fontSize: 13,
                          ),
                        ),
                        if (r != kRadii.last) const SizedBox(width: 8),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(label: 'Appliquer', onPressed: () => Navigator.of(context).pop(filters)),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class _DateChip extends StatelessWidget {
  final int offset;
  final bool selected;
  final VoidCallback onTap;

  const _DateChip({required this.offset, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final date = DateTime.now().add(Duration(days: offset));
    final dayAbbr = kDayAbbr[weekdayIndexForOffset(offset)];
    return Material(
      color: selected ? AppColors.ink : Colors.white,
      borderRadius: AppRadius.smAll,
      child: InkWell(
        borderRadius: AppRadius.smAll,
        onTap: onTap,
        child: Container(
          width: 46,
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            borderRadius: AppRadius.smAll,
            border: selected ? null : Border.all(color: AppColors.inkBorderFainter),
          ),
          child: Column(
            children: [
              Text(
                dayAbbr.toUpperCase(),
                style: AppText.manrope(
                  size: 10,
                  weight: FontWeight.w700,
                  color: selected ? Colors.white.withValues(alpha: 0.7) : AppColors.inkAlpha(0.45),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${date.day}',
                style: AppText.manrope(size: 13.5, weight: FontWeight.w800, color: selected ? Colors.white : AppColors.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
