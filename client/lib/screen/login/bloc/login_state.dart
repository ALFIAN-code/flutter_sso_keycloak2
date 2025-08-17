import 'package:equatable/equatable.dart';

enum LoginStatus { initial, ready, loading, success, error }

class LoginState extends Equatable {
  final LoginStatus status;
  String? errorMessage;
  String? accessToken;
  String? sessionId;
  String? loginUrl;

  LoginState({
    this.status = LoginStatus.initial,
    this.errorMessage,
    this.accessToken,
    this.sessionId,
    this.loginUrl,
  });

  @override
  List<Object?> get props => [
    status,
    errorMessage,
    accessToken,
    sessionId,
    loginUrl,
  ];

  LoginState copyWith({
    LoginStatus? status,
    String? accessToken,
    String? sessionId,
    String? errorMessage,
    String? loginUrl,
  }) {
    return LoginState(
      status: status ?? this.status,
      accessToken: accessToken ?? this.accessToken,
      sessionId: sessionId ?? this.sessionId,
      loginUrl: loginUrl ?? this.loginUrl,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
