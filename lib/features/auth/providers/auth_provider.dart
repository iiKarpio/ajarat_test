import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/api_client.dart';
import '../../../core/constants/app_urls.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  bool _isLoading = false;
  String? _token;
  UserModel? _currentUser;

  // =========================
  // Getters
  // =========================
  bool get isLoading => _isLoading;
  String? get token => _token;
  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _token != null;

  // =========================
  // Auto Login
  // =========================
  Future<bool> tryAutoLogin() async {
    _setLoading(true);

    try {
      final prefs = await SharedPreferences.getInstance();

      if (!prefs.containsKey('auth_token')) {
        return false;
      }

      _token = prefs.getString('auth_token');

      if (prefs.containsKey('user_data')) {
        final userData =
            jsonDecode(prefs.getString('user_data')!) as Map<String, dynamic>;
        _currentUser = UserModel.fromJson(userData);
      }

      return true;
    } catch (e) {
      await _clearSession();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // =========================
  // Login
  // =========================
  Future<void> login(String phone, String password) async {
    if (_isLoading) return;

    _setLoading(true);

    try {
      final response = await _apiClient.post(AppUrls.login, {
        'phone': phone,
        'password': password,
      });

      _token = response['token'];
      if (_token == null) {
        throw Exception('Invalid login response');
      }

      if (response['user'] != null) {
        _currentUser = UserModel.fromJson(response['user']);
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);

      if (_currentUser != null) {
        await prefs.setString('user_data', jsonEncode(_currentUser!.toJson()));
      }
    } catch (e) {
      await _clearSession();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // =========================
  // Register
  // =========================
  Future<void> register({
    required String firstName,
    required String lastName,
    required String phone,
    required String password,
    required String passwordConfirmation,
    required String birthDate,
    required File personalPhoto,
    required File idPhoto,
    String role = 'user',
  }) async {
    if (_isLoading) return;

    _setLoading(true);

    try {
      await _apiClient.postMultipart(
        AppUrls.register,
        {
          'first_name': firstName,
          'last_name': lastName,
          'phone': phone,
          'password': password,
          'password_confirmation': passwordConfirmation,
          'birth_date': birthDate,
          'role': role,
        },
        {'personal_photo': personalPhoto, 'id_photo': idPhoto},
      );
    } finally {
      _setLoading(false);
    }
  }

  // =========================
  // Logout
  // =========================
  Future<void> logout() async {
    try {
      await _apiClient.post(AppUrls.logout, {});
    } catch (_) {}

    await _clearSession();
    notifyListeners();
  }

  // =========================
  // Helpers
  // =========================
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> _clearSession() async {
    _token = null;
    _currentUser = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
