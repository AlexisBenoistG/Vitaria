import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/activity.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../theme/category_style.dart';
import '../../widgets/activity_cards.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/pill_button.dart';
import '../detail/activity_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _categoryFilter = 'tous';
  Future<List<Activity>>? _future;
  String? _loadedForUserId;

  void _load(AppState state) {
    _future = state.activitiesService.list(
      category: _categoryFilter == 'tous' ? null : _categoryFilter,
      budget: state.user?.preferences.budget,
      useMyInterests: _categoryFilter == 'tous',
    );
    _loadedForUserId = state.user?.id;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (_future == null || _loadedForUserId != state.user?.id) {
      _load(state);
    }

    final chips = [
      const CategoryStyle('tous', 'Tous', AppColors.ink),
      ...kCategories,
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() => _load(state));
          await _future;
        },
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Salut !', style: AppText.manrope(size: 24, weight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                      'Des sorties près de ${state.user?.preferences.city ?? ''} · budget ${budgetStyleFor(state.user?.preferences.budget)?.label ?? ''}',
                      style: TextStyle(fontSize: 14, color: AppColors.inkAlpha(0.55)),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              sliver: SliverToBoxAdapter(
                child: SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: chips.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final c = chips[i];
                      return PillButton(
                        label: c.label,
                        selected: _categoryFilter == c.id,
                        onTap: () => setState(() {
                          _categoryFilter = c.id;
                          _load(state);
                        }),
                      );
                    },
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
              sliver: SliverToBoxAdapter(
                child: FutureBuilder<List<Activity>>(
                  future: _future,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Padding(
                        padding: EdgeInsets.only(top: 40),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (snapshot.hasError) {
                      return const EmptyState(text: "Impossible de charger les sorties.\nTire vers le bas pour réessayer.");
                    }
                    final items = snapshot.data ?? [];
                    if (items.isEmpty) {
                      return const EmptyState(
                        text: 'Aucune sortie ne correspond à ces filtres.\nEssaie « Tous » ou un autre budget.',
                      );
                    }

                    final homeStyle = state.user?.preferences.homeStyle ?? 'feed';
                    if (homeStyle == 'liste') {
                      return Column(children: [for (final a in items) ListActivityCard(activity: a, onTap: () => _openDetail(context, a))]);
                    }
                    if (homeStyle == 'bento') {
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 180,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.78,
                        ),
                        itemCount: items.length,
                        itemBuilder: (_, i) => BentoActivityCard(activity: items[i], onTap: () => _openDetail(context, items[i])),
                      );
                    }
                    return Column(
                      children: [
                        for (final a in items) ...[
                          FeedActivityCard(activity: a, onTap: () => _openDetail(context, a)),
                          if (a != items.last) const SizedBox(height: 16),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, Activity activity) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ActivityDetailScreen(activityId: activity.id)));
  }
}
