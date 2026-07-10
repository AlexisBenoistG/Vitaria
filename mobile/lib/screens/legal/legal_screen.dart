import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

enum LegalDoc { cgu, privacy, mentions }

class LegalScreen extends StatelessWidget {
  final LegalDoc doc;
  const LegalScreen({super.key, required this.doc});

  static const _titles = {
    LegalDoc.cgu: "Conditions générales d'utilisation",
    LegalDoc.privacy: 'Politique de confidentialité',
    LegalDoc.mentions: 'Mentions légales',
  };

  static const _bodies = {
    LegalDoc.cgu: [
      'Dernière mise à jour : 1er juillet 2026.',
      "En créant un compte, tu acceptes les présentes conditions générales d'utilisation. Le service recommande des activités de sortie (sport, culture, nature, événements) à partir de tes préférences, ta localisation et ton budget.",
      "Tu es responsable de l'exactitude des informations fournies et de l'usage que tu fais des recommandations. Les informations pratiques (horaires, tarifs, disponibilité) sont fournies à titre indicatif et peuvent changer sans préavis — vérifie-les auprès de l'organisateur avant de te déplacer.",
      'Le compte peut être suspendu en cas d\'usage abusif du service. Tu peux supprimer ton compte à tout moment depuis les paramètres.',
    ],
    LegalDoc.privacy: [
      "Nous collectons ta localisation (ville, rayon de recherche), tes centres d'intérêt et ton budget afin de te proposer des recommandations pertinentes. Ces données sont utilisées uniquement pour le fonctionnement du service.",
      'Tu peux consulter, modifier ou supprimer tes données personnelles à tout moment depuis ton profil et les paramètres de compte. La suppression de compte entraîne l\'effacement de tes envies, préférences et historique.',
      'Conformément au RGPD, tu disposes d\'un droit d\'accès, de rectification, d\'effacement et de portabilité de tes données. Pour l\'exercer, contacte-nous à privacy@vytaria-app.example.',
      'Aucune donnée n\'est vendue à des tiers. Certaines informations peuvent être partagées avec nos partenaires techniques (hébergement, cartographie) dans le seul but de faire fonctionner le service.',
    ],
    LegalDoc.mentions: [
      'Éditeur — Vytaria SAS, société par actions simplifiée au capital de 10 000€, immatriculée au RCS de Lyon.',
      'Directeur de la publication — Le représentant légal de Vytaria SAS.',
      'Hébergement — Hébergeur à préciser, adresse à préciser.',
      'Contact — contact@vytaria-app.example',
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 34),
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
                Expanded(child: Text(_titles[doc]!, style: AppText.manrope(size: 19, weight: FontWeight.w800))),
              ],
            ),
            const SizedBox(height: 16),
            for (final p in _bodies[doc]!) ...[
              Text(p, style: TextStyle(fontSize: 13.5, height: 1.7, color: AppColors.inkAlpha(0.7))),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
