import 'dart:math';
import 'package:latlong2/latlong.dart';

/// Position (approximative) d'une activité sur la carte, autour du centre
/// de la ville de l'utilisateur.
///
/// La distance au centre correspond à la vraie `distanceKm` de l'activité,
/// mais la direction (l'angle) est un pseudo-hash déterministe basé sur
/// l'id — tant que le backend ne stocke pas de vraies coordonnées
/// (latitude/longitude) par activité, on ne peut pas placer le point à sa
/// position géographique exacte. C'est une approximation volontaire, pas
/// un bug : à remplacer si un jour `Activity` gagne des champs lat/lng.
LatLng activityLatLngFor(String activityId, double distanceKm, LatLng cityCenter) {
  final angleDeg = (activityId.hashCode.abs() * 63) % 360;
  final angleRad = angleDeg * pi / 180;

  const kmPerDegreeLat = 111.32;
  final kmPerDegreeLng = 111.32 * cos(cityCenter.latitude * pi / 180);

  final latDelta = (distanceKm * cos(angleRad)) / kmPerDegreeLat;
  final lngDelta = (distanceKm * sin(angleRad)) / kmPerDegreeLng;

  return LatLng(cityCenter.latitude + latDelta, cityCenter.longitude + lngDelta);
}
