import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

var storage = FlutterSecureStorage();

class AuthService {
  var dio = Dio();

  AuthService() {
    dio.options.baseUrl = 'http://192.168.23.213:3000';
    dio.interceptors.add(
      LogInterceptor(requestBody: true, responseBody: true, error: true),
    );
    dio.options.connectTimeout = const Duration(seconds: 10);
    dio.options.receiveTimeout = const Duration(seconds: 10);
  }

  Future<String> login() async {
    // Check if the user is already logged in
    print('get login URL...');
    var response = await dio.get('/auth/login');

    return response.data['data']['login_url'] as String;
  }

  Future<String> getToken() async {
    try {
      var sessionId = await getSession();
      if (sessionId == null || sessionId.isEmpty) {
        throw Exception('Session ID is null or empty');
      }

      print('Getting token with session_id: $sessionId');

      var response = await dio.get(
        '/auth/get-token',
        queryParameters: {'session_id': sessionId},
      );

      if (response.statusCode == 200) {
        var data = response.data['data']['access_token'] as String;
        await saveToken(data);
        print('Token saved successfully');
        return data;
      } else {
        throw Exception('Failed to get token: ${response.data}');
      }
    } on DioException catch (e) {
      print('DioException in getToken: ${e.response?.data}');
      if (e.response?.statusCode == 401) {
        await deleteSession();
        await storage.delete(key: 'access_token');
        throw Exception('Session expired. Please login again.');
      }
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      print('Exception in getToken: $e');
      throw Exception('Failed to get token: $e');
    }
  }

  Future<bool> logout() async {
    var sessionId = await getSession();
    if (sessionId == null) {
      debugPrint('No session found, cannot logout');
      return false;
    }

    var response = await dio.post(
      '/auth/logout',
      queryParameters: {'session_id': sessionId},
    );

    if (response.statusCode == 200) {
      await deleteSession();
      return true;
    } else {
      throw Exception('Logout failed: ${response.data}');
    }
  }

  Future<bool> checkAuth() async {
    // try {
    var sessionId = await getSession();
    print('Checking auth with session_id: $sessionId');
    if (sessionId == null) {
      debugPrint('No session found, user is not authenticated');
      return false;
    }

    var response = await dio.get(
      '/auth/validate-token',
      queryParameters: {'session_id': sessionId},
    );

    if (response.statusCode == 200) {
      debugPrint('User is authenticated');
      return true;
    } else {
      // final refreshed = await refreshToken();
      // return refreshed;
      debugPrint('Token validation failed: ${response.data}');
      await deleteSession();
      return false;
    }
  }

  Future<bool> refreshToken() async {
    final sessionId = await getSession();
    var response = await dio.get(
      '/auth/refresh-token',
      queryParameters: {'session_id': sessionId},
    );

    if (response.statusCode == 200) {
      debugPrint('Token refreshed successfully');
      return true;
    } else {
      debugPrint('Failed to refresh token: ${response.data}');
      await deleteSession();
      return false;
    }
  }

  static Future<void> saveToken(String token) async {
    await storage.write(key: 'access_token', value: token);
  }

  static Future<String?> getTokenFromStorage() async {
    return await storage.read(key: 'access_token');
  }

  static Future<void> saveSession(String sessionId) async {
    // deleteSession(); // Clear any existing session
    await storage.write(key: 'session_id', value: sessionId);
  }

  static Future<String?> getSession() async {
    return await storage.read(key: 'session_id');
  }

  static Future<void> deleteSession() async {
    await storage.delete(key: 'session_id');
  }
}
