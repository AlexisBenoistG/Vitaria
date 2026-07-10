import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/activities_service.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/token_storage.dart';
import '../services/user_service.dart';
import '../widgets/notifications/app_notification.dart';

/// [bootstrapFailed] is distinct from [signedOut]: it means "we have a
/// stored token but couldn't verify it right now" (network/server hiccup),
/// as opposed to "there is no valid session" — so it must NOT wipe the
/// token, and the UI should offer a retry rather than a login form.
enum AuthStatus { unknown, signedOut, signedIn, bootstrapFailed }

class AppState extends ChangeNotifier {
  final AppNotifier notifier;

  late final TokenStorage tokenStorage;
  late final ApiClient apiClient;
  late final AuthService authService;
  late final UserService userService;
  late final ActivitiesService activitiesService;

  AuthStatus status = AuthStatus.unknown;
  VytariaUser? user;
  Set<String> savedIds = {};

  AppState(this.notifier) {
    tokenStorage = TokenStorage();
    apiClient = ApiClient(tokenStorage);
    apiClient.onSessionExpired = _handleSessionExpired;
    authService = AuthService(apiClient, tokenStorage);
    userService = UserService(apiClient);
    activitiesService = ActivitiesService(apiClient);
  }

  bool get isAuthenticated => status == AuthStatus.signedIn;
  bool get onboardingCompleted => user?.preferences.onboardingCompleted ?? false;

  Future<void> bootstrap() async {
    final token = await tokenStorage.accessToken;
    if (token == null) {
      status = AuthStatus.signedOut;
      notifyListeners();
      return;
    }
    try {
      user = await userService.getMe();
      await _loadSavedIds();
      status = AuthStatus.signedIn;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 401 || code == 403) {
        await tokenStorage.clear();
        status = AuthStatus.signedOut;
      } else {
        // Network/server hiccup — keep the stored token and let the user
        // retry instead of forcing them to log back in.
        status = AuthStatus.bootstrapFailed;
        notifier.reportError(e, title: 'Connexion impossible');
      }
    } catch (e) {
      status = AuthStatus.bootstrapFailed;
      notifier.reportError(e, title: 'Connexion impossible');
    }
    notifyListeners();
  }

  void _handleSessionExpired() {
    user = null;
    savedIds = {};
    status = AuthStatus.signedOut;
    notifyListeners();
  }

  Future<void> login({required String email, required String password}) async {
    await authService.login(email: email, password: password);
    user = await userService.getMe();
    await _loadSavedIds();
    status = AuthStatus.signedIn;
    notifyListeners();
  }

  Future<void> loginWithGoogle() async {
    await authService.loginWithGoogle();
    user = await userService.getMe();
    await _loadSavedIds();
    status = AuthStatus.signedIn;
    notifyListeners();
  }

  Future<void> signup({required String email, required String password, required String name}) async {
    await authService.signup(email: email, password: password, name: name);
    user = await userService.getMe();
    savedIds = {};
    status = AuthStatus.signedIn;
    notifyListeners();
  }

  Future<void> logout() async {
    await authService.logout();
    _handleSessionExpired();
  }

  Future<void> deleteAccount() async {
    await authService.deleteAccount();
    _handleSessionExpired();
  }

  Future<void> refreshMe() async {
    user = await userService.getMe();
    notifyListeners();
  }

  Future<void> updatePreferences({
    List<String>? interests,
    String? city,
    int? radiusKm,
    String? budget,
    String? homeStyle,
    bool? onboardingCompleted,
  }) async {
    user = await userService.updatePreferences(
      interests: interests,
      city: city,
      radiusKm: radiusKm,
      budget: budget,
      homeStyle: homeStyle,
      onboardingCompleted: onboardingCompleted,
    );
    notifyListeners();
  }

  Future<void> updateNotifications({bool? notifPush, bool? notifReminders, bool? notifEmails}) async {
    user = await userService.updateNotifications(
      notifPush: notifPush,
      notifReminders: notifReminders,
      notifEmails: notifEmails,
    );
    notifyListeners();
  }

  Future<void> _loadSavedIds() async {
    final saved = await userService.getSaved();
    savedIds = saved.map((a) => a.id).toSet();
  }

  bool isSaved(String activityId) => savedIds.contains(activityId);

  /// Bumped only once a save/unsave is confirmed by the backend — screens
  /// that fetch the full saved list (rather than just checking [isSaved])
  /// should key their refetch off this instead of [savedIds], since
  /// [savedIds] flips optimistically before the network call resolves and
  /// a refetch racing ahead of that call would read stale server state.
  int savedRevision = 0;

  Future<void> toggleSaved(String activityId) async {
    final wasSaved = savedIds.contains(activityId);
    savedIds = {...savedIds};
    wasSaved ? savedIds.remove(activityId) : savedIds.add(activityId);
    notifyListeners();

    try {
      if (wasSaved) {
        await userService.unsaveActivity(activityId);
      } else {
        await userService.saveActivity(activityId);
      }
      savedRevision++;
      notifyListeners();
    } catch (_) {
      savedIds = {...savedIds};
      wasSaved ? savedIds.add(activityId) : savedIds.remove(activityId);
      notifyListeners();
      rethrow;
    }
  }
}
