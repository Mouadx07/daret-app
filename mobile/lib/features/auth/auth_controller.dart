import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/token_storage.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class UserModel {
  final int id;
  final String nom;
  final String email;
  final String? telephone;
  final String role;
  final double score;

  UserModel.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        nom = j['nom'] as String,
        email = j['email'] as String,
        telephone = j['telephone'] as String?,
        role = j['role'] as String,
        score = (j['scoreFiabilite'] as num).toDouble();

  bool get isAdmin => role == 'ADMIN';
}

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  const AuthState(this.status, [this.user]);
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._ref) : super(const AuthState(AuthStatus.unknown)) {
    _restore();
  }

  final Ref _ref;
  Dio get _dio => _ref.read(dioProvider);
  TokenStorage get _storage => _ref.read(tokenStorageProvider);

  Future<void> _restore() async {
    final token = await _storage.read();
    if (token == null) {
      state = const AuthState(AuthStatus.unauthenticated);
      return;
    }
    try {
      final res = await _dio.get('/users/me');
      state = AuthState(AuthStatus.authenticated, UserModel.fromJson(res.data as Map<String, dynamic>));
    } catch (_) {
      // Jeton expiré ou serveur injoignable : retour à l'écran de connexion.
      if (state.status == AuthStatus.unknown) {
        state = const AuthState(AuthStatus.unauthenticated);
      }
    }
  }

  /// Les erreurs (DioException) remontent à l'écran, qui affiche le message de l'API.
  Future<void> login(String email, String password) async {
    final res = await _dio.post('/auth/login', data: {'email': email.trim(), 'motDePasse': password});
    await _setSession(res.data as Map<String, dynamic>);
  }

  Future<void> register(String nom, String email, String password, String telephone) async {
    final res = await _dio.post('/auth/register', data: {
      'nom': nom.trim(),
      'email': email.trim(),
      'motDePasse': password,
      'telephone': telephone.trim(),
    });
    await _setSession(res.data as Map<String, dynamic>);
  }

  Future<void> updateProfile(String nom, String telephone) async {
    final res = await _dio.put('/users/me', data: {
      'nom': nom.trim(),
      'telephone': telephone.trim(),
    });
    state = AuthState(AuthStatus.authenticated, UserModel.fromJson(res.data as Map<String, dynamic>));
  }

  Future<void> changePassword(String oldPassword, String newPassword) async {
    await _dio.put('/users/me/password', data: {
      'ancienMotDePasse': oldPassword,
      'nouveauMotDePasse': newPassword,
    });
  }

  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } catch (_) {}
    await _storage.clear();
    state = const AuthState(AuthStatus.unauthenticated);
  }

  Future<void> onUnauthorized() async {
    await _storage.clear();
    state = const AuthState(AuthStatus.unauthenticated);
  }

  Future<void> _setSession(Map<String, dynamic> data) async {
    await _storage.save(data['token'] as String);
    state = AuthState(AuthStatus.authenticated, UserModel.fromJson(data['user'] as Map<String, dynamic>));
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) => AuthController(ref));
