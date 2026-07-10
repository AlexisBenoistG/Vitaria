import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_theme.dart';
import '../../widgets/notifications/app_notification.dart';
import '../../widgets/pill_button.dart';
import '../../widgets/toggle_switch.dart';
import '../legal/legal_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user;
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          children: [
            Row(
              children: [
                Material(
                  color: Colors.white,
                  shape: const CircleBorder(side: BorderSide(color: AppColors.inkBorderSoft)),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: const SizedBox(width: 36, height: 36, child: Icon(Icons.chevron_left, size: 20, color: AppColors.ink)),
                  ),
                ),
                const SizedBox(width: 12),
                Text('Paramètres', style: AppText.manrope(size: 20, weight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 24),
            const _SectionLabel('COMPTE'),
            const SizedBox(height: 10),
            _Card(
              child: Column(
                children: [
                  _AccountRow(label: 'Email', value: user.email, showBorder: true),
                  const _AccountRow(label: 'Mot de passe', value: '••••••••', showBorder: false),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const _SectionLabel("AFFICHAGE DE L'ACCUEIL"),
            const SizedBox(height: 10),
            _Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Choisis comment les sorties recommandées s'affichent sur l'accueil.",
                      style: TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.inkAlpha(0.55)),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        PillButton(
                          label: 'Feed',
                          selected: user.preferences.homeStyle == 'feed',
                          onTap: () => guardAction(context, () => state.updatePreferences(homeStyle: 'feed')),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          fontSize: 12.5,
                        ),
                        PillButton(
                          label: 'Liste',
                          selected: user.preferences.homeStyle == 'liste',
                          onTap: () => guardAction(context, () => state.updatePreferences(homeStyle: 'liste')),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          fontSize: 12.5,
                        ),
                        PillButton(
                          label: 'Bento',
                          selected: user.preferences.homeStyle == 'bento',
                          onTap: () => guardAction(context, () => state.updatePreferences(homeStyle: 'bento')),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          fontSize: 12.5,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const _SectionLabel('NOTIFICATIONS'),
            const SizedBox(height: 10),
            _Card(
              child: Column(
                children: [
                  _NotifRow(
                    label: 'Notifications push',
                    sub: 'Nouvelles sorties recommandées près de toi',
                    value: user.notifications.notifPush,
                    onTap: () => guardAction(context, () => state.updateNotifications(notifPush: !user.notifications.notifPush)),
                    showBorder: true,
                  ),
                  _NotifRow(
                    label: 'Rappels de sorties',
                    sub: 'Un rappel avant une sortie ajoutée à tes envies',
                    value: user.notifications.notifReminders,
                    onTap: () =>
                        guardAction(context, () => state.updateNotifications(notifReminders: !user.notifications.notifReminders)),
                    showBorder: true,
                  ),
                  _NotifRow(
                    label: 'Emails',
                    sub: 'Actus et offres par email',
                    value: user.notifications.notifEmails,
                    onTap: () => guardAction(context, () => state.updateNotifications(notifEmails: !user.notifications.notifEmails)),
                    showBorder: false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const _SectionLabel('INFORMATIONS LÉGALES'),
            const SizedBox(height: 10),
            _Card(
              child: Column(
                children: [
                  _NavRow(
                    label: "Conditions générales d'utilisation",
                    showBorder: true,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LegalScreen(doc: LegalDoc.cgu))),
                  ),
                  _NavRow(
                    label: 'Politique de confidentialité',
                    showBorder: true,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LegalScreen(doc: LegalDoc.privacy))),
                  ),
                  _NavRow(
                    label: 'Mentions légales',
                    showBorder: false,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LegalScreen(doc: LegalDoc.mentions))),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () async {
                  try {
                    await context.read<AppState>().logout();
                    if (context.mounted) Navigator.of(context).popUntil((route) => route.isFirst);
                  } catch (e) {
                    if (context.mounted) context.read<AppNotifier>().reportError(e, title: 'Déconnexion impossible');
                  }
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  side: const BorderSide(color: AppColors.inkBorderFainter),
                  shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
                ),
                child: Text('Se déconnecter', style: AppText.manrope(size: 14.5, weight: FontWeight.w700, color: AppColors.ink)),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _confirmDelete(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  side: BorderSide(color: AppColors.danger.withValues(alpha: 0.3)),
                  shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
                ),
                child: Text('Supprimer mon compte', style: AppText.manrope(size: 14.5, weight: FontWeight.w700, color: AppColors.danger)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, 34 + MediaQuery.of(sheetContext).padding.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 4),
                  decoration: BoxDecoration(color: AppColors.inkAlpha(0.2), borderRadius: AppRadius.tinyAll),
                ),
              ),
              const SizedBox(height: 14),
              Text('Supprimer ton compte ?', style: AppText.manrope(size: 17, weight: FontWeight.w800)),
              const SizedBox(height: 14),
              Text(
                'Cette action est définitive. Tes envies, préférences et historique seront effacés.',
                style: TextStyle(fontSize: 13.5, height: 1.5, color: AppColors.inkAlpha(0.6)),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    Navigator.of(sheetContext).pop();
                    try {
                      await context.read<AppState>().deleteAccount();
                      if (context.mounted) {
                        context.read<AppNotifier>().success('Compte supprimé', message: 'Tes données ont bien été effacées.');
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      }
                    } catch (e) {
                      if (context.mounted) context.read<AppNotifier>().reportError(e, title: 'Suppression impossible');
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.danger,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
                  ),
                  child: Text('Confirmer la suppression', style: AppText.manrope(size: 14.5, weight: FontWeight.w700, color: Colors.white)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    side: const BorderSide(color: AppColors.inkBorderFainter),
                    shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
                  ),
                  child: Text('Annuler', style: AppText.manrope(size: 14.5, weight: FontWeight.w700, color: AppColors.ink)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppText.manrope(size: 12, weight: FontWeight.w700, color: AppColors.inkAlpha(0.5), letterSpacing: 0.04));
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.inkBorderFaint),
        borderRadius: AppRadius.lgAll,
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _AccountRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showBorder;
  const _AccountRow({required this.label, required this.value, required this.showBorder});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(border: showBorder ? const Border(bottom: BorderSide(color: AppColors.inkBorderFaint)) : null),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: AppColors.inkAlpha(0.5))),
          const SizedBox(height: 3),
          Text(value, style: AppText.manrope(size: 14.5, weight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _NotifRow extends StatelessWidget {
  final String label;
  final String sub;
  final bool value;
  final VoidCallback onTap;
  final bool showBorder;

  const _NotifRow({required this.label, required this.sub, required this.value, required this.onTap, required this.showBorder});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(border: showBorder ? const Border(bottom: BorderSide(color: AppColors.inkBorderFaint)) : null),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppText.manrope(size: 14, weight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(sub, style: TextStyle(fontSize: 12, height: 1.4, color: AppColors.inkAlpha(0.5))),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ToggleSwitch(value: value, onTap: onTap),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  final String label;
  final bool showBorder;
  final VoidCallback onTap;
  const _NavRow({required this.label, required this.showBorder, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(border: showBorder ? const Border(bottom: BorderSide(color: AppColors.inkBorderFaint)) : null),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(label, style: AppText.manrope(size: 14, weight: FontWeight.w600))),
            Icon(Icons.chevron_right, size: 18, color: AppColors.inkAlpha(0.3)),
          ],
        ),
      ),
    );
  }
}
