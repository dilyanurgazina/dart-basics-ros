// ROS (VSK 2) по дисциплине Flutter/Dart.
// Курс Stepik 127625: "iOS, Android или кроссплатформенность? Основы Dart".
// Проект демонстрирует основы Dart: переменные и типы, коллекции,
// классы и null safety, функции высшего порядка, асинхронность.

import 'lib/models.dart';
import 'lib/tasks.dart';

Future<void> main() async {
  final students = <Student>[
    Student('Нургазина Дильназ', '23.316', [95, 88, 100, 92]),
    Student('Студент А', '23.316', [70, 65, 80, 74]),
    Student('Студент Б', '23.316', [55, 60, 58, 62]),
  ];

  print('=== Успеваемость студентов ===');
  print(gradesReport(students));

  print('=== Лучшие студенты (средний балл от 75) ===');
  for (final s in topStudents(students, 75)) {
    print(s);
  }

  print('\n=== Поиск студента (null safety) ===');
  print(findStudent(students, 'Нургазина Дильназ') ?? 'не найден');
  print(findStudent(students, 'Неизвестный') ?? 'не найден');

  print('\n=== Частота слов ===');
  final text = 'dart flutter dart кроссплатформенность flutter dart';
  wordFrequency(text).forEach((word, count) => print('$word: $count'));

  print('\n=== Курсы (async/await) ===');
  final courses = await loadCourses();
  for (final c in courses) {
    print(c);
  }
}
