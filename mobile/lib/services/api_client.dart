import 'package:dio/dio.dart';
import '../config.dart';
import 'token_storage.dart';

/// Thin wrapper around Dio that attaches the bearer access token to every
/// request and transparently refreshes it once on a 401 before giving up.
class ApiClient {
  final TokenStorage tokenStorage;
  late final Dio dio;

  /// Called when the refresh token itself is rejected — the caller should
  /// clear local state and send the user back to the login screen.
  void Function()? onSessionExpired;

  ApiClient(this.tokenStorage) {
    dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl, connectTimeout: const Duration(seconds: 15)));

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (!options.extra.containsKey('skipAuth')) {
            final token = await tokenStorage.accessToken;
            if (token != null) options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final isAuthRoute = error.requestOptions.path.startsWith('/auth/');
          if (error.response?.statusCode == 401 && !isAuthRoute) {
            final refreshed = await _tryRefresh();
            if (refreshed != null) {
              final retryOptions = error.requestOptions;
              retryOptions.headers['Authorization'] = 'Bearer $refreshed';
              try {
                final response = await dio.fetch(retryOptions);
                return handler.resolve(response);
              } catch (_) {
                // fall through to session-expired handling below
              }
            }
            onSessionExpired?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  Future<String?> _tryRefresh() async {
    final refreshToken = await tokenStorage.refreshToken;
    if (refreshToken == null) return null;
    try {
      final response = await dio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(extra: {'skipAuth': true}),
      );
      final newAccess = response.data['accessToken'] as String;
      final newRefresh = response.data['refreshToken'] as String;
      await tokenStorage.save(accessToken: newAccess, refreshToken: newRefresh);
      return newAccess;
    } catch (_) {
      await tokenStorage.clear();
      return null;
    }
  }
}
