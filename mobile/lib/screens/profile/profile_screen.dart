import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/activity.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_theme.dart';
import '../../theme/category_style.dart';
import '../../widgets/notifications/app_notification.dart';
import '../detail/activity_detail_screen.dart';
import '../settings/settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<List<Activity>>? _savedFuture;
  Future<List<HistoryEntry>>? _historyFuture;
  int? _loadedForRevision;

  void _reload() {
    final userService = context.read<AppState>().userService;
    _savedFuture = userService.getSaved();
    _historyFuture = userService.getHistory();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user;
    if (user == null) return const SizedBox.shrink();

    // IndexedStack keeps this tab alive, so a save/unsave triggered from
    // another tab (e.g. the detail screen) won't rebuild it on its own —
    // re-fetch once AppState confirms the mutation landed. Keying off
    // savedRevision (not savedIds) avoids racing the optimistic update:
    // savedIds flips before the network call resolves, so a refetch tied
    // to it can reach the backend before the save/unsave is committed.
    if (_loadedForRevision != state.savedRevision) {
      _loadedForRevision = state.savedRevision;
      _reload();
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            setState(_reload);
            await Future.wait([_savedFuture!, _historyFuture!]);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Text(user.initials, style: AppText.manrope(size: 18, weight: FontWeight.w800, color: Colors.white)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: AppText.manrope(size: 18, weight: FontWeight.w800)),
                        const SizedBox(height: 2),
                        Text(
                          '${user.preferences.city} · rayon ${user.preferences.radiusKm} km',
                          style: TextStyle(fontSize: 13, color: AppColors.inkAlpha(0.55)),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.white,
                    shape: const CircleBorder(side: BorderSide(color: AppColors.inkBorderSoft)),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
                      child: const SizedBox(width: 38, height: 38, child: Icon(Icons.settings_outlined, size: 18, color: AppColors.ink)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FutureBuilder<List<HistoryEntry>>(
                future: _historyFuture,
                builder: (context, snapshot) {
                  final history = snapshot.data ?? [];
                  return Row(
                    children: [
                      _StatBox(value: '${history.length}', label: 'Sorties faites'),
                      const SizedBox(width: 10),
                      _StatBox(value: '${state.savedIds.length}', label: 'Envies'),
                      const SizedBox(width: 10),
                      _StatBox(value: budgetStyleFor(user.preferences.budget)?.label ?? '—', label: 'Budget'),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              Text('Mes envies', style: AppText.manrope(size: 14, weight: FontWeight.w700)),
              const SizedBox(height: 10),
              FutureBuilder<List<Activity>>(
                future: _savedFuture,
                builder: (context, snapshot) {
                  final saved = snapshot.data ?? [];
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const SizedBox(height: 90, child: Center(child: CircularProgressIndicator()));
                  }
                  if (saved.isEmpty) {
                    return Text(
                      "Rien pour l'instant — ouvre une sortie depuis l'accueil et ajoute-la à tes envies.",
                      style: TextStyle(fontSize: 13.5, height: 1.5, color: AppColors.inkAlpha(0.5)),
                    );
                  }
                  return SizedBox(
                    height: 118,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: saved.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) => _SavedCard(activity: saved[i]),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              Text('Mes préférences', style: AppText.manrope(size: 14, weight: FontWeight.w700)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final cat in kCategories)
                    _PrefChip(
                      label: cat.label,
                      selected: user.preferences.interests.contains(cat.id),
                      selectedColor: AppColors.ink,
                      onTap: () {
                        final interests = {...user.preferences.interests};
                        interests.contains(cat.id) ? interests.remove(cat.id) : interests.add(cat.id);
                        guardAction(context, () => state.updatePreferences(interests: interests.toList()));
                      },
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final b in kBudgets)
                    _PrefChip(
                      label: b.label,
                      selected: user.preferences.budget == b.id,
                      selectedColor: AppColors.accent,
                      onTap: () => guardAction(context, () => state.updatePreferences(budget: b.id)),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text('Historique', style: AppText.manrope(size: 14, weight: FontWeight.w700)),
              const SizedBox(height: 10),
              FutureBuilder<List<HistoryEntry>>(
                future: _historyFuture,
                builder: (context, snapshot) {
                  final history = snapshot.data ?? [];
                  if (snapshot.connectionState == ConnectionState.done && history.isEmpty) {
                    return Text(
                      'Aucune sortie enregistrée pour le moment.',
                      style: TextStyle(fontSize: 13.5, color: AppColors.inkAlpha(0.5)),
                    );
                  }
                  return Column(
                    children: [
                      for (final h in history)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.inkBorderFaint))),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(h.activity.title, style: AppText.manrope(size: 13.5, weight: FontWeight.w700)),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(color: categoryStyleFor(h.activity.category).color, shape: BoxShape.circle),
                                      ),
                                      const SizedBox(width: 5),
                                      Text(categoryStyleFor(h.activity.category).label, style: TextStyle(fontSize: 12, color: AppColors.inkAlpha(0.5))),
                                    ],
                                  ),
                                ],
                              ),
                              Text('${h.visitedAt.day}/${h.visitedAt.month}', style: TextStyle(fontSize: 12.5, color: AppColors.inkAlpha(0.45))),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  const _StatBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.inkBorderFaint), borderRadius: AppRadius.mdAll),
        child: Column(
          children: [
            Text(value, style: AppText.manrope(size: 18, weight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, color: AppColors.inkAlpha(0.5))),
          ],
        ),
      ),
    );
  }
}

class _SavedCard extends StatelessWidget {
  final Activity activity;
  const _SavedCard({required this.activity});

  @override
  Widget build(BuildContext context) {
    final cat = categoryStyleFor(activity.category);
    return Material(
      color: Colors.white,
      borderRadius: AppRadius.mdAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ActivityDetailScreen(activityId: activity.id))),
        child: Container(
          width: 150,
          decoration: BoxDecoration(border: Border.all(color: AppColors.inkBorderFaint)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(height: 70, width: double.infinity, color: Color.lerp(Colors.white, cat.color, 0.2)),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(activity.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.manrope(size: 12.5, weight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(priceLabel(activity.price), style: TextStyle(fontSize: 11, color: AppColors.inkAlpha(0.5))),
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

class _PrefChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  const _PrefChip({required this.label, required this.selected, required this.selectedColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? selectedColor : Colors.white,
      borderRadius: AppRadius.pillAll,
      child: InkWell(
        borderRadius: AppRadius.pillAll,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: AppRadius.pillAll,
            border: selected ? null : Border.all(color: AppColors.inkBorderSoft),
          ),
          child: Text(label, style: AppText.manrope(size: 12.5, weight: FontWeight.w700, color: selected ? Colors.white : AppColors.ink)),
        ),
      ),
    );
  }
}
