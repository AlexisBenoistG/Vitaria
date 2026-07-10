import 'package:latlong2/latlong.dart';

/// Coordonnées approximatives (centre-ville) des grandes villes françaises,
/// utilisées pour centrer la carte tant qu'on n'a pas de vrai géocodage des
/// activités (voir map_pins.dart). Ville par défaut : Lyon, comme le reste
/// de l'app (onboarding, préférences).
const Map<String, LatLng> _kCityCoordinates = {
  'paris': LatLng(48.8566, 2.3522),
  'lyon': LatLng(45.7640, 4.8357),
  'marseille': LatLng(43.2965, 5.3698),
  'toulouse': LatLng(43.6047, 1.4442),
  'nice': LatLng(43.7102, 7.2620),
  'nantes': LatLng(47.2184, -1.5536),
  'strasbourg': LatLng(48.5734, 7.7521),
  'montpellier': LatLng(43.6108, 3.8767),
  'bordeaux': LatLng(44.8378, -0.5792),
  'lille': LatLng(50.6292, 3.0573),
  'rennes': LatLng(48.1173, -1.6778),
  'reims': LatLng(49.2583, 4.0317),
  'le havre': LatLng(49.4944, 0.1079),
  'saint-etienne': LatLng(45.4397, 4.3872),
  'saint-étienne': LatLng(45.4397, 4.3872),
  'toulon': LatLng(43.1242, 5.9280),
  'grenoble': LatLng(45.1885, 5.7245),
  'dijon': LatLng(47.3220, 5.0415),
  'angers': LatLng(47.4784, -0.5632),
  'nimes': LatLng(43.8367, 4.3601),
  'nîmes': LatLng(43.8367, 4.3601),
  'villeurbanne': LatLng(45.7667, 4.8794),
  'le mans': LatLng(48.0061, 0.1996),
  'aix-en-provence': LatLng(43.5297, 5.4474),
  'clermont-ferrand': LatLng(45.7772, 3.0870),
  'brest': LatLng(48.3904, -4.4861),
  'tours': LatLng(47.3941, 0.6848),
  'limoges': LatLng(45.8336, 1.2611),
  'amiens': LatLng(49.8941, 2.2958),
  'perpignan': LatLng(42.6887, 2.8948),
  'metz': LatLng(49.1193, 6.1757),
  'besancon': LatLng(47.2378, 6.0241),
  'besançon': LatLng(47.2378, 6.0241),
  'orleans': LatLng(47.9029, 1.9093),
  'orléans': LatLng(47.9029, 1.9093),
  'rouen': LatLng(49.4431, 1.0993),
  'mulhouse': LatLng(47.7508, 7.3359),
  'caen': LatLng(49.1829, -0.3707),
  'nancy': LatLng(48.6921, 6.1844),
  'avignon': LatLng(43.9493, 4.8055),
};

const LatLng kDefaultCityCenter = LatLng(45.7640, 4.8357); // Lyon

/// Centre approximatif de [city]. Retombe sur Lyon si la ville n'est pas
/// reconnue (recherche libre côté onboarding, pas de géocodage réel pour
/// l'instant).
LatLng cityCenterFor(String? city) {
  if (city == null || city.trim().isEmpty) return kDefaultCityCenter;
  return _kCityCoordinates[city.trim().toLowerCase()] ?? kDefaultCityCenter;
}
