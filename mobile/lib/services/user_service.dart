import '../models/activity.dart';
import '../models/user.dart';
import 'api_client.dart';

class UserService {
  final ApiClient _client;
  UserService(this._client);

  Future<VytariaUser> getMe() async {
    final response = await _client.dio.get('/me');
    return VytariaUser.fromJson(response.data as Map<String, dynamic>);
  }

  Future<VytariaUser> updatePreferences({
    List<String>? interests,
    String? city,
    int? radiusKm,
    String? budget,
    String? homeStyle,
    bool? onboardingCompleted,
  }) async {
    final data = <String, dynamic>{};
    if (interests != null) data['interests'] = interests;
    if (city != null) data['city'] = city;
    if (radiusKm != null) data['radiusKm'] = radiusKm;
    if (budget != null) data['budget'] = budget;
    if (homeStyle != null) data['homeStyle'] = homeStyle;
    if (onboardingCompleted != null) data['onboardingCompleted'] = onboardingCompleted;

    final response = await _client.dio.patch('/me/preferences', data: data);
    return VytariaUser.fromJson(response.data as Map<String, dynamic>);
  }

  Future<VytariaUser> updateNotifications({bool? notifPush, bool? notifReminders, bool? notifEmails}) async {
    final data = <String, dynamic>{};
    if (notifPush != null) data['notifPush'] = notifPush;
    if (notifReminders != null) data['notifReminders'] = notifReminders;
    if (notifEmails != null) data['notifEmails'] = notifEmails;

    final response = await _client.dio.patch('/me/notifications', data: data);
    return VytariaUser.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<Activity>> getSaved() async {
    final response = await _client.dio.get('/me/saved');
    return (response.data as List).map((e) => Activity.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveActivity(String activityId) async {
    await _client.dio.post('/me/saved/$activityId');
  }

  Future<void> unsaveActivity(String activityId) async {
    await _client.dio.delete('/me/saved/$activityId');
  }

  Future<List<HistoryEntry>> getHistory() async {
    final response = await _client.dio.get('/me/history');
    return (response.data as List).map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> registerDeviceToken(String token, String platform) async {
    await _client.dio.post('/me/device-tokens', data: {'token': token, 'platform': platform});
  }
}
