import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/activity.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../theme/category_style.dart';
import '../../theme/date_labels.dart';
import '../../theme/map_pins.dart';
import '../../widgets/activity_cards.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/pill_button.dart';
import '../detail/activity_detail_screen.dart';
import 'filter_sheet.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _queryController = TextEditingController();
  String _query = '';
  String _category = 'tous';
  SearchFilters _filters = const SearchFilters(budget: 'illimite', radiusKm: 10, dateOffset: null);
  bool _mapView = false;
  String? _selectedMapId;

  Future<List<Activity>>? _future;
  String _lastKey = '';

  void _maybeReload() {
    final key = '$_query|$_category|${_filters.budget}|${_filters.radiusKm}|${_filters.dateOffset}';
    if (key == _lastKey && _future != null) return;
    _lastKey = key;
    final state = context.read<AppState>();
    _future = state.activitiesService.list(
      q: _query.isEmpty ? null : _query,
      category: _category == 'tous' ? null : _category,
      budget: _filters.budget,
      maxDistanceKm: _filters.radiusKm,
      day: _filters.dateOffset == null ? null : weekdayIndexForOffset(_filters.dateOffset!),
    );
  }

  @override
  Widget build(BuildContext context) {
    _maybeReload();

    final chips = [const CategoryStyle('tous', 'Tous', AppColors.ink), ...kCategories];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Text('Recherche', style: AppText.manrope(size: 22, weight: FontWeight.w800)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _queryController,
                      onChanged: (v) => setState(() => _query = v),
                      style: const TextStyle(fontSize: 14.5, color: AppColors.ink),
                      decoration: InputDecoration(
                        hintText: 'Une activité, un quartier…',
                        hintStyle: TextStyle(color: AppColors.inkAlpha(0.4)),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.inkBorderSoft),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.inkBorderSoft),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () async {
                        final result = await showFilterSheet(context, _filters);
                        if (result != null) setState(() => _filters = result);
                      },
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.inkBorderSoft),
                        ),
                        child: const Icon(Icons.tune, size: 18, color: AppColors.ink),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: chips.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final c = chips[i];
                    return PillButton(label: c.label, selected: _category == c.id, onTap: () => setState(() => _category = c.id));
                  },
                ),
              ),
            ),
            if (_filters.dateOffset != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(100)),
                      child: Text(
                        dateFilterLabel(_filters.dateOffset!),
                        style: AppText.manrope(size: 12, weight: FontWeight.w700, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () => setState(() => _filters = _filters.copyWith(clearDate: true)),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(color: AppColors.inkAlpha(0.08), shape: BoxShape.circle),
                        child: const Icon(Icons.close, size: 13, color: AppColors.ink),
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppColors.inkBorderFaint),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PillButton(label: 'Liste', selected: !_mapView, onTap: () => setState(() => _mapView = false), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), fontSize: 12.5),
                    const SizedBox(width: 4),
                    PillButton(label: 'Carte', selected: _mapView, onTap: () => setState(() => _mapView = true), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), fontSize: 12.5),
                  ],
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Activity>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final items = snapshot.data ?? [];
                  if (_mapView) {
                    return _MapView(
                      items: items,
                      selectedId: _selectedMapId,
                      onSelectPin: (id) => setState(() => _selectedMapId = id),
                      onOpenDetail: _openDetail,
                    );
                  }
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                    child: items.isEmpty
                        ? const EmptyState(text: "Aucun résultat.\nEssaie d'élargir tes filtres.")
                        : Column(children: [for (final a in items) ListActivityCard(activity: a, onTap: () => _openDetail(a))]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetail(Activity activity) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ActivityDetailScreen(activityId: activity.id)));
  }
}

class _MapView extends StatelessWidget {
  final List<Activity> items;
  final String? selectedId;
  final ValueChanged<String> onSelectPin;
  final void Function(Activity) onOpenDetail;

  const _MapView({required this.items, required this.selectedId, required this.onSelectPin, required this.onOpenDetail});

  @override
  Widget build(BuildContext context) {
    Activity? selected;
    if (selectedId != null) {
      for (final a in items) {
        if (a.id == selectedId) {
          selected = a;
          break;
        }
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              height: 340,
              width: double.infinity,
              color: const Color(0xFFE4E9DD),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      CustomPaint(painter: _GridPainter(), size: Size.infinite),
                      Align(
                        alignment: Alignment.center,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: AppColors.ink,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [BoxShadow(color: AppColors.inkAlpha(0.14), blurRadius: 0, spreadRadius: 7)],
                          ),
                        ),
                      ),
                      for (final a in items)
                        _MapPin(
                          activity: a,
                          areaSize: constraints.biggest,
                          onTap: () => onSelectPin(a.id),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (selected != null)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.inkBorderFaint)),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Color.lerp(Colors.white, categoryStyleFor(selected.category).color, 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(selected.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.manrope(size: 13.5, weight: FontWeight.w700)),
                        const SizedBox(height: 3),
                        Text(
                          '${categoryStyleFor(selected.category).label} · ${selected.distanceKm.toStringAsFixed(1)} km · ${priceLabel(selected.price)}',
                          style: TextStyle(fontSize: 12, color: AppColors.inkAlpha(0.55)),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: () => onOpenDetail(selected!),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('Voir', style: AppText.manrope(size: 12.5, weight: FontWeight.w700, color: Colors.white)),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                'Touche un point sur la carte pour voir le détail.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.inkAlpha(0.5)),
              ),
            ),
        ],
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  final Activity activity;
  final Size areaSize;
  final VoidCallback onTap;
  const _MapPin({required this.activity, required this.areaSize, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final pos = pinPositionFor(activity.id, activity.distanceKm);
    const pinSize = 24.0;
    return Positioned(
      left: areaSize.width * pos.leftPct / 100 - pinSize / 2,
      top: areaSize.height * pos.topPct / 100 - pinSize / 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: pinSize,
          height: pinSize,
          decoration: BoxDecoration(
            color: categoryStyleFor(activity.category).color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.inkAlpha(0.06)
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 36) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    for (double x = 0; x < size.width; x += 36) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => false;
}
