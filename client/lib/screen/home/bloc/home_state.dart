enum HomeStatus {
  initial,
  loading,
  loaded,
  error,
  authenticated,
  unauthenticated,
}

class HomeState {
  final HomeStatus status;
  final String? errorMessage;
  String? sessionId;
  String? accessToken;

  HomeState({
    this.status = HomeStatus.initial,
    this.errorMessage,
    this.sessionId,
    this.accessToken,
  });

  HomeState copyWith({
    HomeStatus? status,
    String? errorMessage,
    String? sessionId,
    String? accessToken,
  }) {
    return HomeState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      sessionId: sessionId ?? this.sessionId,
      accessToken: accessToken ?? this.accessToken,
    );
  }
}
