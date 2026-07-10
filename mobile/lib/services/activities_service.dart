import '../models/activity.dart';
import 'api_client.dart';

class ActivitiesService {
  final ApiClient _client;
  ActivitiesService(this._client);

  Future<List<Activity>> list({
    String? category,
    String? budget,
    int? maxDistanceKm,
    String? q,
    int? day,
    bool useMyInterests = false,
  }) async {
    final query = <String, dynamic>{};
    if (category != null) query['category'] = category;
    if (budget != null) query['budget'] = budget;
    if (maxDistanceKm != null) query['maxDistanceKm'] = maxDistanceKm;
    if (q != null && q.isNotEmpty) query['q'] = q;
    if (day != null) query['day'] = day;
    if (useMyInterests) query['useMyInterests'] = true;

    final response = await _client.dio.get('/activities', queryParameters: query);
    return (response.data as List).map((e) => Activity.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Activity> getById(String id) async {
    final response = await _client.dio.get('/activities/$id');
    return Activity.fromJson(response.data as Map<String, dynamic>);
  }
}
