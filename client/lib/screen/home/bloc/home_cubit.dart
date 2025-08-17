import 'package:bloc/bloc.dart';
import 'package:client/main.dart';
import 'package:client/screen/home/bloc/home_state.dart';
import 'package:client/screen/login/bloc/login_cubit.dart';
import 'package:client/screen/splash/bloc/splash_cubit.dart';
import 'package:client/service/auth_service.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeState());

  Future<void> getToken() async {
    emit(state.copyWith(status: HomeStatus.loading));
    String token = await getIt<AuthService>().getToken();
    String sessionId = await AuthService.getSession() ?? '';
    if (sessionId.isEmpty) {
      emit(
        state.copyWith(
          status: HomeStatus.error,
          errorMessage: 'Session ID is empty',
        ),
      );
      return;
    }
    emit(state.copyWith(status: HomeStatus.loaded, accessToken: token));
  }

  Future<void> logout() async {
    emit(state.copyWith(status: HomeStatus.loading));
    await getIt<AuthService>().logout();
    await getIt<SplashCubit>().checkLogin();
    emit(state.copyWith(status: HomeStatus.unauthenticated));
  }
}
