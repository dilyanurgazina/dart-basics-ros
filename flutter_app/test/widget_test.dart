// Widget-тесты приложения "Журнал успеваемости":
// экран входа, валидация формы, регистрация через LocalAuthService,
// вкладки главного экрана, добавление оценки и статистики.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';
import 'package:flutter_app/services/auth_service.dart';
import 'package:flutter_app/state/app_state.dart';

void main() {
  group('AppState (unit)', () {
    test('статистика демо-данных считается корректно', () {
      final state = AppState();
      expect(state.studentCount, 8);
      expect(state.excellentCount, 2);
      expect(state.atRiskCount, 2);
      expect(state.groupAverage, greaterThan(70));
      expect(state.gradeDistribution.values.fold(0, (a, b) => a + b), 38);
    });

    test('добавление оценки меняет средний балл и распределение', () {
      final state = AppState();
      final before = state.findById(3)!; // Студент Б, зона риска
      final distBefore = state.gradeDistribution['90-100'];
      state.addGrade(3, 100);
      final after = state.findById(3)!;
      expect(after.grades.length, before.grades.length + 1);
      expect(after.average, greaterThan(before.average));
      expect(state.gradeDistribution['90-100'], distBefore! + 1);
    });

    test('добавление и удаление студента', () {
      final state = AppState();
      final added = state.addStudent(name: 'Новый', group: '23.316');
      expect(state.studentCount, 9);
      state.removeStudent(added.id);
      expect(state.studentCount, 8);
    });

    test('оценка вне диапазона отклоняется', () {
      final state = AppState();
      expect(() => state.addGrade(1, 101), throwsArgumentError);
    });
  });

  group('Экраны (widget)', () {
    Future<void> pumpApp(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        GradeBookApp(authService: LocalAuthService()),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('экран входа отображается', (tester) async {
      await pumpApp(tester);
      expect(find.text('Журнал успеваемости'), findsOneWidget);
      expect(find.text('Вход в приложение'), findsOneWidget);
      expect(find.text('Войти'), findsOneWidget);
      expect(find.text('Нет аккаунта? Зарегистрироваться'), findsOneWidget);
    });

    testWidgets('пустая форма входа показывает ошибки валидации',
        (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Войти'));
      await tester.pumpAndSettle();
      expect(find.text('Введите почту'), findsOneWidget);
      expect(find.text('Введите пароль'), findsOneWidget);
    });

    testWidgets('регистрация ведёт на главный экран с вкладками',
        (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Нет аккаунта? Зарегистрироваться'));
      await tester.pumpAndSettle();
      expect(find.text('Создание аккаунта'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Имя'),
        'Дильназ',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Почта'),
        'dilnaz@uib.kz',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Пароль'),
        'secret1',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Повторите пароль'),
        'secret1',
      );
      await tester.tap(find.text('Зарегистрироваться'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      // Главный экран: 4 вкладки и графики.
      expect(find.text('Главная'), findsWidgets);
      expect(find.text('Студенты'), findsOneWidget);
      expect(find.text('Оценка'), findsOneWidget);
      expect(find.text('Профиль'), findsOneWidget);
      expect(find.text('Распределение оценок'), findsOneWidget);
      expect(find.textContaining('Здравствуйте, Дильназ'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Уровни успеваемости'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Уровни успеваемости'), findsOneWidget);
    });

    testWidgets('вкладка студентов: поиск фильтрует список', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Нет аккаунта? Зарегистрироваться'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Имя'),
        'Дильназ',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Почта'),
        'dilnaz@uib.kz',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Пароль'),
        'secret1',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Повторите пароль'),
        'secret1',
      );
      await tester.tap(find.text('Зарегистрироваться'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Студенты').last);
      await tester.pumpAndSettle();
      expect(find.text('Нургазина Дильназ'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Поиск по имени или группе'),
        'Студент А',
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ListTile, 'Студент А'), findsOneWidget);
      expect(
        find.widgetWithText(ListTile, 'Нургазина Дильназ'),
        findsNothing,
      );
    });

    testWidgets('добавление оценки через вкладку Оценка', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Нет аккаунта? Зарегистрироваться'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Имя'),
        'Дильназ',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Почта'),
        'dilnaz@uib.kz',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Пароль'),
        'secret1',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Повторите пароль'),
        'secret1',
      );
      await tester.tap(find.text('Зарегистрироваться'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Оценка').last);
      await tester.pumpAndSettle();
      expect(find.text('Новая оценка'), findsOneWidget);

      await tester.tap(find.byType(DropdownButtonFormField<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Студент Б · 23.316').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Оценка числом 0-100'),
        '100',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Сохранить оценку'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Оценка 100 добавлена'), findsOneWidget);
    });
  });
}
