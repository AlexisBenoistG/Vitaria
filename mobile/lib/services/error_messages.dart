import 'package:dio/dio.dart';

/// Turns any caught error into a short, user-facing French explanation
/// instead of a generic "something went wrong" — network failures, timeouts
/// and backend validation errors each get their own wording.
String describeError(Object error) {
  if (error is DioException) return _describeDioError(error);
  return 'Une erreur inattendue est survenue.';
}

String _describeDioError(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return 'La connexion met trop de temps à répondre. Vérifie ta connexion et réessaie.';
    case DioExceptionType.connectionError:
      return 'Impossible de joindre le serveur. Vérifie ta connexion internet.';
    case DioExceptionType.badCertificate:
      return 'La connexion sécurisée au serveur a échoué.';
    case DioExceptionType.cancel:
      return 'Requête annulée.';
    case DioExceptionType.badResponse:
      return _describeResponseError(error);
    case DioExceptionType.unknown:
    default:
      return 'Une erreur réseau est survenue. Réessaie.';
  }
}

String _describeResponseError(DioException error) {
  final data = error.response?.data;
  final rawMessage = data is Map ? data['message'] : null;

  String? message;
  if (rawMessage is String) {
    message = rawMessage;
  } else if (rawMessage is List && rawMessage.isNotEmpty) {
    message = rawMessage.first.toString();
  }
  if (message != null && message.trim().isNotEmpty) return message;

  switch (error.response?.statusCode) {
    case 400:
      return 'La demande est invalide.';
    case 401:
      return 'Ta session a expiré, reconnecte-toi.';
    case 403:
      return "Tu n'as pas accès à cette action.";
    case 404:
      return 'Introuvable.';
    case 409:
      return 'Cette information est déjà utilisée.';
    case 422:
      return 'Certaines informations sont invalides.';
    case 429:
      return 'Trop de tentatives, réessaie dans un instant.';
    default:
      return 'Le serveur a rencontré un problème. Réessaie plus tard.';
  }
}
