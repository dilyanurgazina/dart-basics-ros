// Golden-скриншоты экранов приложения в телефонном вьюпорте 390x844.
// Запуск: flutter test --update-goldens test/golden_test.dart
// Готовые PNG копируются в папку screenshots/ проекта.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/screens/login_screen.dart';
import 'package:flutter_app/screens/main_shell.dart';
import 'package:flutter_app/screens/register_screen.dart';
import 'package:flutter_app/screens/student_detail_screen.dart';
import 'package:flutter_app/services/auth_service.dart';
import 'package:flutter_app/state/app_state.dart';
import 'package:flutter_app/theme/app_theme.dart';

Future<void> loadFonts() async {
  // Шрифты лежат в кэше Flutter SDK: ищем папку artifacts/material_fonts,
  // поднимаясь вверх от исполняемого файла тестового раннера.
  Directory? fontsDir;
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    final candidate = Directory('${dir.path}/artifacts/material_fonts');
    if (candidate.existsSync()) {
      fontsDir = candidate;
      break;
    }
    final candidate2 = Directory(
      '${dir.path}/../artifacts/material_fonts',
    );
    if (candidate2.existsSync()) {
      fontsDir = candidate2;
      break;
    }
    dir = dir.parent;
  }
  if (fontsDir == null) return;
  final dir0 = fontsDir;

  Future<void> addFont(String family, String file) async {
    final f = File('${dir0.path}/$file');
    if (!f.existsSync()) return;
    final loader = FontLoader(family)
      ..addFont(
        f.readAsBytes().then((b) => ByteData.view(b.buffer)),
      );
    await loader.load();
  }

  await addFont('Roboto', 'Roboto-Regular.ttf');
  await addFont('Roboto', 'Roboto-Medium.ttf');
  await addFont('Roboto', 'Roboto-Bold.ttf');
  await addFont('MaterialIcons', 'MaterialIcons-Regular.otf');
}

Widget wrap(Widget child, AppState state) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildLightTheme(),
    darkTheme: buildDarkTheme(),
    themeMode: state.themeMode,
    home: child,
  );
}

void main() {
  setUpAll(loadFonts);

  Future<void> setPhoneViewport(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('golden: экран входа', (tester) async {
    await setPhoneViewport(tester);
    final state = AppState();
    await tester.pumpWidget(
      wrap(LoginScreen(authService: LocalAuthService(), state: state), state),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(LoginScreen),
      matchesGoldenFile('goldens/login.png'),
    );
  });

  testWidgets('golden: экран регистрации', (tester) async {
    await setPhoneViewport(tester);
    final state = AppState();
    await tester.pumpWidget(
      wrap(
        RegisterScreen(authService: LocalAuthService(), state: state),
        state,
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(RegisterScreen),
      matchesGoldenFile('goldens/register.png'),
    );
  });

  testWidgets('golden: главная с графиками', (tester) async {
    await setPhoneViewport(tester);
    final state = AppState()..setUser(name: 'Дильназ', email: 'dilnaz@uib.kz');
    await tester.pumpWidget(
      wrap(MainShell(state: state, authService: LocalAuthService()), state),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MainShell),
      matchesGoldenFile('goldens/dashboard.png'),
    );
  });

  testWidgets('golden: список студентов', (tester) async {
    await setPhoneViewport(tester);
    final state = AppState()..setUser(name: 'Дильназ', email: 'dilnaz@uib.kz');
    await tester.pumpWidget(
      wrap(MainShell(state: state, authService: LocalAuthService()), state),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Студенты').last);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MainShell),
      matchesGoldenFile('goldens/students.png'),
    );
  });

  testWidgets('golden: детали студента', (tester) async {
    await setPhoneViewport(tester);
    final state = AppState();
    await tester.pumpWidget(
      wrap(StudentDetailScreen(state: state, studentId: 1), state),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(StudentDetailScreen),
      matchesGoldenFile('goldens/student_detail.png'),
    );
  });

  testWidgets('golden: добавление оценки', (tester) async {
    await setPhoneViewport(tester);
    final state = AppState()..setUser(name: 'Дильназ', email: 'dilnaz@uib.kz');
    await tester.pumpWidget(
      wrap(MainShell(state: state, authService: LocalAuthService()), state),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Оценка').last);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MainShell),
      matchesGoldenFile('goldens/add_grade.png'),
    );
  });
}
