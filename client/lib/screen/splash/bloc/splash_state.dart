class SplashState {
  bool isAuthenticated;

  SplashState({this.isAuthenticated = false});

  SplashState copyWith({bool? isAuthenticated}) {
    return SplashState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}
