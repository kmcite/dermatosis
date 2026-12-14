import 'package:dermatosis/business/authentication.dart';
import 'package:dermatosis/business/doctors.dart';
import 'package:dermatosis/business/imageries.dart';
import 'package:dermatosis/business/patients.dart';
import 'package:dermatosis/business/recently_modified.dart';
import 'package:dermatosis/business/search.dart';
import 'package:dermatosis/business/settings.dart';
import 'package:dermatosis/business/todays_patients.dart';
import 'package:dermatosis/repositories/authentication_repository.dart';
import 'package:dermatosis/repositories/doctors_repository.dart';
import 'package:dermatosis/repositories/imageries_repository.dart';
import 'package:dermatosis/repositories/patients_repository.dart';
import 'package:dermatosis/screens/authentication/authentication_page.dart';
import 'package:dermatosis/screens/home/home_page.dart';
import 'package:dermatosis/screens/patients/patient_page.dart';
import 'package:dermatosis/screens/patients/patients_page.dart';
import 'package:dermatosis/screens/search/search_page.dart';
import 'package:dermatosis/screens/settings/settings_page.dart';
import 'package:dermatosis/services/store.dart';
import 'package:dermatosis/utils/themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_database/shared_database.dart';

export 'dart:async';
export 'dart:io';

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: _home),
    GoRoute(path: '/register', builder: (_, _) => const RegisterPage()),
    GoRoute(
      path: '/forgot-password',
      builder: (_, _) => const ForgotPasswordPage(),
    ),
    GoRoute(path: '/search', builder: (_, _) => const SearchPage()),
    GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
    GoRoute(path: '/patients', builder: (_, _) => const PatientsPage()),
    GoRoute(
      path: '/patients/:id',
      builder: (_, state) =>
          PatientPage(state.pathParameters['id'] ?? ''),
    ),
  ],
);

Widget _home(BuildContext context, GoRouterState state) {
  final authentication = context.watch<AuthenticationProvider>();
  if (authentication.restoring) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
  return authentication.isAuthenticated
      ? const HomePage()
      : const AuthenticationPage();
}

void main() async {
  FlutterNativeSplash.preserve(
    widgetsBinding: WidgetsFlutterBinding.ensureInitialized(),
  );
  try {
    await StoreService().init();
  } on SharedDatabaseException catch (e) {
    debugPrint('shared database unavailable: $e');
  }
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    FlutterNativeSplash.remove();
    return MultiProvider(
      providers: [
        storeServiceProvider,
        patientsRepositoryProvider,
        doctorsRepositoryProvider,
        imageriesRepositoryProvider,
        authenticationRepositoryProvider,
        authenticationProvider,
        patientsProvider,
        searchProvider,
        settingsProvider,
        imageriesProvider,
        doctorsProvider,
        recentlyModifiedProvider,
        todaysPatientsProvider,
      ],
      child: const _ThemedApp(),
    );
  }
}

class _ThemedApp extends StatelessWidget {
  const _ThemedApp();

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<SettingsProvider>().themeMode;
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      routerConfig: _router,
    );
  }
}
