// Точка входа Flutter-приложения по курсу Stepik 127625.
// Уроки 7-9: первое приложение на Flutter, форма регистрации,
// авторизация через Firebase.
//
// Firebase инициализируется, если проект настроен (google-services.json
// для Android, firebase_options.dart для Web). Если инициализация не
// удалась, приложение работает через LocalAuthService с тем же
// интерфейсом, чтобы экраны регистрации и входа работали сразу.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AuthService authService;
  try {
    await Firebase.initializeApp();
    authService = FirebaseAuthService();
  } catch (_) {
    authService = LocalAuthService();
  }
  runApp(GradeBookApp(authService: authService));
}

class GradeBookApp extends StatefulWidget {
  final AuthService authService;

  const GradeBookApp({super.key, required this.authService});

  @override
  State<GradeBookApp> createState() => _GradeBookAppState();
}

class _GradeBookAppState extends State<GradeBookApp> {
  final AppState _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        return MaterialApp(
          title: 'Журнал успеваемости',
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(),
          darkTheme: buildDarkTheme(),
          themeMode: _state.themeMode,
          home: LoginScreen(authService: widget.authService, state: _state),
        );
      },
    );
  }
}
