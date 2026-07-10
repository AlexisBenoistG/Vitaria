import 'package:dio/dio.dart';
import '../models/user.dart';
import 'api_client.dart';
import 'token_storage.dart';

class AuthResult {
  final SortirUser user;
  AuthResult(this.user);
}

class AuthService {
  final ApiClient _client;
  final TokenStorage _tokens;

  AuthService(this._client, this._tokens);

  Future<void> signup({required String email, required String password, required String name}) async {
    final response = await _client.dio.post(
      '/auth/signup',
      data: {'email': email, 'password': password, 'name': name},
      options: Options(extra: {'skipAuth': true}),
    );
    await _tokens.save(
      accessToken: response.data['accessToken'] as String,
      refreshToken: response.data['refreshToken'] as String,
    );
  }

  Future<void> login({required String email, required String password}) async {
    final response = await _client.dio.post(
      '/auth/login',
      data: {'email': email, 'password': password},
      options: Options(extra: {'skipAuth': true}),
    );
    await _tokens.save(
      accessToken: response.data['accessToken'] as String,
      refreshToken: response.data['refreshToken'] as String,
    );
  }

  Future<void> logout() async {
    final refreshToken = await _tokens.refreshToken;
    if (refreshToken != null) {
      try {
        await _client.dio.post('/auth/logout', data: {'refreshToken': refreshToken});
      } catch (_) {
        // best-effort — clear local tokens regardless
      }
    }
    await _tokens.clear();
  }

  Future<void> deleteAccount() async {
    await _client.dio.post('/auth/delete-account');
    await _tokens.clear();
  }
}
