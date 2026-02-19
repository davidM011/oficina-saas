import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/http_client.dart';

enum AuthStatus { idle, loading, authenticated, error }

class AuthState {
  const AuthState({
    this.status = AuthStatus.idle,
    this.errorMessage,
  });

  final AuthStatus status;
  final String? errorMessage;

  AuthState copyWith({AuthStatus? status, String? errorMessage}) {
    return AuthState(
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._dio) : super(const AuthState()) {
    unawaited(checkAuth());
  }

  final Dio _dio;

  Future<void> checkAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token != null && token.isNotEmpty) {
      state = const AuthState(status: AuthStatus.authenticated);
    } else {
      state = const AuthState(status: AuthStatus.idle);
    }
  }

  Future<void> login(String email, String password) async {
    state = const AuthState(status: AuthStatus.loading);

    try {
      final response = await _dio.post<dynamic>(
        '/login',
        data: {'email': email, 'password': password},
      );

      final data = response.data;
      if (data is! Map || data['access_token'] == null) {
        throw Exception('Resposta de login invalida');
      }

      final token = data['access_token'] as String;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', token);

      state = const AuthState(status: AuthStatus.authenticated);
    } on DioException catch (e) {
      final message = e.response?.data is Map
          ? (e.response?.data['detail']?.toString() ?? 'Falha no login')
          : 'Falha no login';
      state = AuthState(status: AuthStatus.error, errorMessage: message);
    } catch (e) {
      state = AuthState(status: AuthStatus.error, errorMessage: e.toString());
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    state = const AuthState(status: AuthStatus.idle);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final dio = ref.watch(dioProvider);
  return AuthNotifier(dio);
});
