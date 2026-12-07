// Модели данных: классы, наследование, null safety.

class Student {
  final String name;
  final String group;
  final List<int> grades;

  Student(this.name, this.group, this.grades);

  double get average =>
      grades.isEmpty ? 0 : grades.reduce((a, b) => a + b) / grades.length;

  String get level {
    if (average >= 90) return 'отлично';
    if (average >= 75) return 'хорошо';
    if (average >= 60) return 'удовлетворительно';
    return 'нужно подтянуть';
  }

  @override
  String toString() =>
      '$name (гр. $group): средний балл ${average.toStringAsFixed(1)} - $level';
}

class Course {
  final String title;
  final String platform;
  final bool completed;

  const Course(this.title, this.platform, {this.completed = false});

  @override
  String toString() =>
      '$title ($platform) - ${completed ? 'пройден' : 'в процессе'}';
}

// Пример работы с nullable-типами: функция может вернуть null.
String? findStudent(List<Student> students, String name) {
  for (final s in students) {
    if (s.name == name) return s.toString();
  }
  return null;
}
