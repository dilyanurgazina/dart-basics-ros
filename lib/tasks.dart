// Практические задачи по основам Dart: коллекции, функции, async.

import 'models.dart';

// Задача 1. Коллекции: подсчитать частоту слов в тексте.
Map<String, int> wordFrequency(String text) {
  final result = <String, int>{};
  for (final word in text.toLowerCase().split(RegExp(r'\s+'))) {
    if (word.isEmpty) continue;
    result[word] = (result[word] ?? 0) + 1;
  }
  return result;
}

// Задача 2. Функции высшего порядка: отобрать студентов со средним баллом
// не ниже порога и отсортировать по убыванию.
List<Student> topStudents(List<Student> students, double threshold) {
  final filtered = students.where((s) => s.average >= threshold).toList();
  filtered.sort((a, b) => b.average.compareTo(a.average));
  return filtered;
}

// Задача 3. Асинхронность: имитация загрузки данных с задержкой.
Future<List<Course>> loadCourses() async {
  await Future<void>.delayed(const Duration(milliseconds: 300));
  return const [
    Course('iOS, Android или кроссплатформенность? Основы Dart', 'Stepik',
        completed: true),
    Course('Flutter/Dart', 'UIB', completed: true),
    Course('CISCO: Computer Network Design', 'UIB'),
  ];
}

// Задача 4. Строки и форматирование: таблица успеваемости.
String gradesReport(List<Student> students) {
  final buffer = StringBuffer();
  buffer.writeln('Студент | Группа | Средний балл | Уровень');
  for (final s in students) {
    buffer.writeln(
        '${s.name} | ${s.group} | ${s.average.toStringAsFixed(1)} | ${s.level}');
  }
  return buffer.toString();
}
