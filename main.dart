// ROS (VSK 2) по дисциплине Flutter/Dart.
// Курс Stepik 127625: "iOS, Android или кроссплатформенность? Основы Dart".
//
// Консольное приложение учёта успеваемости студентов.
// Запуск:  dart run main.dart            - демонстрационный сценарий
//          dart run main.dart --menu     - интерактивное меню
//
// Приложение демонстрирует темы курса: типы и null safety, коллекции,
// классы и наследование, функции высшего порядка, асинхронность,
// работу с JSON-файлами, обработку ошибок и модульную структуру.

import 'dart:io';

import 'lib/grade_service.dart';
import 'lib/models.dart';
import 'lib/storage.dart';
import 'lib/utils.dart';

const storagePath = 'data/gradebook.json';

Future<void> main(List<String> args) async {
  final storage = JsonStorage(storagePath);
  var book = await storage.load();

  if (book.students.isEmpty) {
    book = seedData();
    await storage.save(book);
    print('Создан журнал с демонстрационными данными: $storagePath\n');
  }

  final service = GradeService(book);

  if (args.contains('--menu')) {
    await runMenu(service, storage, book);
  } else {
    await runDemo(service, storage, book);
  }
}

/// Демонстрационные данные: студенты группы 23.316 и курсы семестра.
GradeBook seedData() {
  return GradeBook(
    students: [
      Student(
        id: 1,
        name: 'Нургазина Дильназ',
        group: '23.316',
        email: 'dilnaz@uib.kz',
        grades: [95, 88, 100, 92, 90],
      ),
      Student(
        id: 2,
        name: 'Студент А',
        group: '23.316',
        email: 'student.a@uib.kz',
        grades: [70, 65, 80, 74],
      ),
      Student(
        id: 3,
        name: 'Студент Б',
        group: '23.316',
        email: 'student.b@uib.kz',
        grades: [55, 60, 58, 62, 49],
      ),
      Student(
        id: 4,
        name: 'Студент В',
        group: '23.317',
        email: 'student.c@uib.kz',
        grades: [82, 79, 85],
      ),
    ],
    courses: const [
      Course(
        id: 1,
        title: 'iOS, Android или кроссплатформенность? Основы Dart',
        platform: 'Stepik',
        completed: true,
      ),
      Course(
        id: 2,
        title: 'Разработка приложений на Flutter/Dart',
        platform: 'UIB',
        completed: true,
      ),
      Course(
        id: 3,
        title: 'CISCO: Computer Network Design',
        platform: 'UIB',
      ),
    ],
  );
}

/// Демонстрационный сценарий: все функции приложения по шагам.
Future<void> runDemo(
  GradeService service,
  JsonStorage storage,
  GradeBook book,
) async {
  print('=== 1. Таблица успеваемости ===');
  print(Formatters.gradesTable(service.students));

  print('=== 2. Лучшие студенты (средний балл от 75) ===');
  for (final s in service.topStudents(75)) {
    print(s);
  }

  print('\n=== 3. Поиск по имени (null safety) ===');
  print(service.findByName('Дильназ') ?? 'не найден');
  print(service.findByName('Неизвестный') ?? 'не найден');

  print('\n=== 4. Добавление студента и оценок ===');
  final added = service.addStudent(
    name: 'Студент Г',
    group: '23.316',
    email: 'student.d@uib.kz',
  );
  service.addGrade(added.id, 77);
  service.addGrade(added.id, 84);
  print(service.findById(added.id));

  print('\n=== 5. Обработка ошибок валидации ===');
  try {
    service.addStudent(name: 'Дубликат', group: '23.316', email: 'dilnaz@uib.kz');
  } on ValidationException catch (e) {
    print('Ожидаемая ошибка: ${e.message}');
  }
  try {
    service.addGrade(added.id, 150);
  } on ValidationException catch (e) {
    print('Ожидаемая ошибка: ${e.message}');
  }

  print('\n=== 6. Статистика группы ===');
  print(service.statistics());
  print(Formatters.distributionBars(service.gradeDistribution()));

  print('=== 7. Курсы семестра (async/await) ===');
  final courses = await service.loadCoursesFromApi();
  for (final c in courses) {
    print(c);
  }

  print('\n=== 8. Анализ текста: частота слов ===');
  const text = 'dart flutter dart кроссплатформенность flutter dart мобильная разработка';
  wordFrequency(text).forEach((word, count) => print('$word: $count'));
  print('Самое частое слово: ${mostFrequentWord(text)}');

  print('\n=== 9. Сохранение и повторная загрузка JSON ===');
  await storage.save(book);
  final reloaded = await storage.load();
  print('Загружено студентов из файла: ${reloaded.students.length}');
  print('Проверка round-trip: '
      '${reloaded.students.first.name} - ${reloaded.students.first.average}');
}

/// Интерактивное меню для ручной работы с журналом.
Future<void> runMenu(
  GradeService service,
  JsonStorage storage,
  GradeBook book,
) async {
  while (true) {
    print('\n--- Журнал успеваемости ---');
    print('1. Показать студентов');
    print('2. Добавить студента');
    print('3. Добавить оценку');
    print('4. Статистика группы');
    print('5. Сохранить и выйти');
    stdout.write('Выбор: ');
    final choice = stdin.readLineSync()?.trim();

    try {
      switch (choice) {
        case '1':
          print(Formatters.gradesTable(service.students));
        case '2':
          stdout.write('Имя: ');
          final name = stdin.readLineSync() ?? '';
          stdout.write('Группа: ');
          final group = stdin.readLineSync() ?? '';
          stdout.write('Почта: ');
          final email = stdin.readLineSync() ?? '';
          final s = service.addStudent(name: name, group: group, email: email);
          print('Добавлен: $s');
        case '3':
          stdout.write('ID студента: ');
          final id = int.parse(stdin.readLineSync() ?? '');
          stdout.write('Оценка 0-100: ');
          final grade = int.parse(stdin.readLineSync() ?? '');
          service.addGrade(id, grade);
          print(service.findById(id));
        case '4':
          print(service.statistics());
          print(Formatters.distributionBars(service.gradeDistribution()));
        case '5':
          await storage.save(book);
          print('Сохранено в $storagePath');
          return;
        default:
          print('Неизвестный пункт меню');
      }
    } on AppException catch (e) {
      print('Ошибка: ${e.message}');
    } on FormatException {
      print('Ошибка: введите число');
    }
  }
}
