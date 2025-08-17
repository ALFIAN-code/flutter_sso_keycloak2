import 'package:bloc/bloc.dart';
import 'package:client/main.dart';
import 'package:client/screen/splash/bloc/splash_state.dart';
import 'package:client/service/auth_service.dart';

class SplashCubit extends Cubit<SplashState> {
  // final AuthService authService = AuthService();

  SplashCubit() : super(SplashState());

  Future<void> checkLogin() async {
    final isLoggedIn = await getIt<AuthService>().checkAuth();

    if (isLoggedIn) {
      emit(state.copyWith(isAuthenticated: true));
    } else {
      emit(state.copyWith(isAuthenticated: false));
    }
  }

  void setAuthenticated(bool isAuthenticated) {
    emit(state.copyWith(isAuthenticated: isAuthenticated));
  }
}
