import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import '../config.dart';
import '../models/user.dart';
import 'api_client.dart';
import 'token_storage.dart';

class AuthResult {
  final VytariaUser user;
  AuthResult(this.user);
}

class AuthService {
  final ApiClient _client;
  final TokenStorage _tokens;
  final GoogleSignIn _google = GoogleSignIn(
    scopes: const ['email'],
    clientId: kIsWeb ? AppConfig.googleWebClientId : null,
    serverClientId: kIsWeb ? null : AppConfig.googleWebClientId,
  );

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

  Future<void> loginWithGoogle() async {
    final account = await _google.signIn();
    if (account == null) throw Exception('Connexion Google annulée.');

    final googleAuth = await account.authentication;
    final idToken = googleAuth.idToken;
    if (idToken == null) throw Exception('Jeton Google introuvable.');

    final response = await _client.dio.post(
      '/auth/google',
      data: {'idToken': idToken},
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
