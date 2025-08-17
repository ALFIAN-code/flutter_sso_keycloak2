import 'package:client/screen/home/home.dart';
import 'package:client/screen/login/login.dart';
import 'package:client/screen/splash/bloc/splash_cubit.dart';
import 'package:client/screen/splash/bloc/splash_state.dart';
import 'package:client/service/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

final GetIt getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  // Register services
  getIt.registerLazySingleton<AuthService>(() => AuthService());

  // Register BLoCs as singletons
  getIt.registerLazySingleton<SplashCubit>(() => SplashCubit());
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupServiceLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SSO Client',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: BlocBuilder<SplashCubit, SplashState>(
        bloc: getIt<SplashCubit>(),
        builder: (context, state) {
          if (state.isAuthenticated) {
            return const HomePage();
          } else {
            return const LoginPage();
          }
        },
      ),
      scaffoldMessengerKey: rootScaffoldMessengerKey,
    );
  }
}
