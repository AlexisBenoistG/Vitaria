import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/activity.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_theme.dart';
import '../../theme/category_style.dart';
import '../../widgets/notifications/app_notification.dart';
import '../../widgets/placeholder_pattern.dart';

class ActivityDetailScreen extends StatefulWidget {
  final String activityId;
  const ActivityDetailScreen({super.key, required this.activityId});

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
  late Future<Activity> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<AppState>().activitiesService.getById(widget.activityId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FutureBuilder<Activity>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Sortie introuvable.'),
                  const SizedBox(height: 12),
                  TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Retour')),
                ],
              ),
            );
          }
          return _DetailBody(activity: snapshot.data!);
        },
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  final Activity activity;
  const _DetailBody({required this.activity});

  @override
  Widget build(BuildContext context) {
    final cat = categoryStyleFor(activity.category);
    final state = context.watch<AppState>();
    final saved = state.isSaved(activity.id);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 260,
                  width: double.infinity,
                  child: Stack(
                    children: [
                      PlaceholderPattern(categoryColor: cat.color, lightMix: 0.20, darkMix: 0.10, stripeWidth: 24),
                      Positioned(
                        top: 16,
                        left: 20,
                        child: Material(
                          color: Colors.white.withValues(alpha: 0.92),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.of(context).pop(),
                            child: const SizedBox(
                              width: 38,
                              height: 38,
                              child: Icon(Icons.chevron_left, color: AppColors.ink),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(width: 9, height: 9, decoration: BoxDecoration(color: cat.color, shape: BoxShape.circle)),
                          const SizedBox(width: 8),
                          Text(
                            '${cat.label} · ${activity.location}'.toUpperCase(),
                            style: AppText.manrope(size: 12.5, weight: FontWeight.w700, color: AppColors.inkAlpha(0.6), letterSpacing: 0.04),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(activity.title, style: AppText.manrope(size: 24, weight: FontWeight.w800, height: 1.25)),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          _StatCard(value: '${_fmtKm(activity.distanceKm)} km', label: 'Distance'),
                          const SizedBox(width: 10),
                          _StatCard(value: activity.duration, label: 'Durée'),
                          const SizedBox(width: 10),
                          _StatCard(value: priceLabel(activity.price), label: 'Budget'),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(activity.description, style: TextStyle(fontSize: 14.5, height: 1.6, color: AppColors.inkAlpha(0.75))),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.only(top: 14),
                        decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.inkBorderFaint))),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Infos pratiques', style: AppText.manrope(size: 13, weight: FontWeight.w700)),
                            const SizedBox(height: 10),
                            Text('Adresse — à préciser', style: TextStyle(fontSize: 13.5, color: AppColors.inkAlpha(0.6))),
                            const SizedBox(height: 8),
                            Text('Horaires — à préciser', style: TextStyle(fontSize: 13.5, color: AppColors.inkAlpha(0.6))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(24, 14, 24, 14 + MediaQuery.of(context).padding.bottom),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.inkBorderFaint))),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: null,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    side: const BorderSide(color: AppColors.inkBorderSoft),
                    shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
                  ),
                  child: Text('Itinéraire', style: AppText.manrope(size: 14.5, weight: FontWeight.w700, color: AppColors.ink)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: () => guardAction(
                    context,
                    () => context.read<AppState>().toggleSaved(activity.id),
                    errorTitle: saved ? 'Retrait impossible' : 'Ajout impossible',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: saved ? AppColors.ink : AppColors.accent,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
                  ),
                  child: Text(
                    saved ? 'Ajouté à mes envies ✓' : 'Ajouter à mes envies',
                    style: AppText.manrope(size: 14.5, weight: FontWeight.w700, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.inkBorderFaint),
          borderRadius: AppRadius.mdAll,
        ),
        child: Column(
          children: [
            Text(value, style: AppText.manrope(size: 14.5, weight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11.5, color: AppColors.inkAlpha(0.5))),
          ],
        ),
      ),
    );
  }
}

String _fmtKm(double km) {
  return km % 1 == 0 ? km.toStringAsFixed(0) : km.toStringAsFixed(1);
}
