// Утилиты: валидация, форматирование таблиц, анализ текста.
//
// Темы курса: регулярные выражения, работа со строками,
// StringBuffer, коллекции Map и Set.

import 'models.dart';

class Validators {
  /// Проверить, что строка не пустая после обрезки пробелов.
  static void requireNonEmpty(String value, String fieldName) {
    if (value.trim().isEmpty) {
      throw ValidationException('Поле "$fieldName" не должно быть пустым');
    }
  }

  /// Проверить формат электронной почты.
  static void requireEmail(String email) {
    final pattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]+$');
    if (!pattern.hasMatch(email.trim())) {
      throw ValidationException('Некорректная почта: $email');
    }
  }
}

class Formatters {
  /// Таблица успеваемости студентов.
  static String gradesTable(List<Student> students) {
    final buffer = StringBuffer();
    buffer.writeln('ID | Студент | Группа | Оценки | Средний | Уровень');
    buffer.writeln('-' * 72);
    for (final s in students) {
      final grades = s.grades.isEmpty ? '-' : s.grades.join(', ');
      buffer.writeln(
        '${s.id} | ${s.name} | ${s.group} | $grades | '
        '${s.average.toStringAsFixed(1)} | ${s.level}',
      );
    }
    return buffer.toString();
  }

  /// Распределение оценок по диапазонам в виде текстовых полос.
  static String distributionBars(Map<String, int> distribution) {
    final buffer = StringBuffer();
    distribution.forEach((range, count) {
      buffer.writeln('$range: ${'#' * count} ($count)');
    });
    return buffer.toString();
  }
}

/// Частота слов в тексте: слово -> количество вхождений.
Map<String, int> wordFrequency(String text) {
  final result = <String, int>{};
  for (final word in text.toLowerCase().split(RegExp(r'\s+'))) {
    if (word.isEmpty) continue;
    result[word] = (result[word] ?? 0) + 1;
  }
  return result;
}

/// Самое частое слово текста или null для пустого текста.
String? mostFrequentWord(String text) {
  final frequency = wordFrequency(text);
  if (frequency.isEmpty) return null;
  return frequency.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
}
