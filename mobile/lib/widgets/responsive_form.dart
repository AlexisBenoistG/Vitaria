import 'package:flutter/material.dart';

/// Contraint le contenu (formulaires, étapes d'onboarding) à une largeur
/// confortable et le centre horizontalement.
///
/// Sur mobile (viewport < [maxWidth]) ça ne change rien : le contenu prend
/// toute la largeur disponible comme avant. Sur web/desktop (fenêtre large),
/// ça évite que les champs et boutons s'étirent d'un bord à l'autre de
/// l'écran — le formulaire reste lisible, centré, comme une "carte".
class ResponsiveFormWidth extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsiveFormWidth({super.key, required this.child, this.maxWidth = 440});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
