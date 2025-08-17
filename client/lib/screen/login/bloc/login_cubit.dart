import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:bloc/bloc.dart';
import 'package:client/main.dart';
import 'package:client/screen/login/bloc/login_state.dart';
import 'package:client/service/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginState()) {
    _initDeepLinks();
  }

  late AppLinks _appLinks;

  StreamSubscription<Uri>? _linkSubscription; // Tambahkan ini

  Future<void> launchLogin() async {
    emit(state.copyWith(status: LoginStatus.loading));
    if (state.loginUrl != null) {
      launchUrl(Uri.parse(state.loginUrl!));
    } else {
      rootScaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(content: Text('Login URL is not available')),
      );
    }
  }

  Future<void> getLoginUrl() async {
    print('Fetching login URL...');
    emit(state.copyWith(status: LoginStatus.loading));
    var result = await getIt<AuthService>().login();
    emit(state.copyWith(loginUrl: result, status: LoginStatus.ready));
    rootScaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text('Login URL retrieved successfully')),
    );
  }

  void _initDeepLinks() {
    _appLinks = AppLinks();

    _linkSubscription = _appLinks.uriLinkStream.listen(
      (Uri uri) {
        handleDeepLink(uri);
      },
      onError: (error) {
        emit(
          state.copyWith(
            status: LoginStatus.error,
            errorMessage: 'Deep link error: $error',
          ),
        );
      },
    );
  }

  Future<void> handleDeepLink(Uri uri) async {
    if (uri.scheme == 'com.belajar.sso.client' &&
        uri.host == 'auth' &&
        uri.path == '/success') {
      final sessionId = uri.queryParameters['session_id'];
      if (sessionId != null) {
        await AuthService.saveSession(sessionId);
        await getToken();
        emit(state.copyWith(status: LoginStatus.success, sessionId: sessionId));
      } else {
        emit(
          state.copyWith(
            status: LoginStatus.error,
            errorMessage: 'Missing callback parameters: sessionId=$sessionId',
          ),
        );
      }
    } else {
      print('Unknown deep link: $uri');
    }
  }

  Future<void> getToken() async {
    try {
      final token = await getIt<AuthService>().getToken();
      await AuthService.saveToken(token);
    } catch (e) {
      print('Error getting token: $e');
      throw Exception('Failed to get token: $e');
    }
  }

  @override
  Future<void> close() {
    _linkSubscription?.cancel();
    return super.close();
  }
}
