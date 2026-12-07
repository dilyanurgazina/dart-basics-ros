// Модель студента для экранов приложения.
// Логика повторяет консольную часть проекта (lib/models.dart в корне):
// средний балл, уровень успеваемости, медиана.

class Student {
  final int id;
  final String name;
  final String group;
  final List<int> grades;

  const Student({
    required this.id,
    required this.name,
    required this.group,
    required this.grades,
  });

  double get average =>
      grades.isEmpty ? 0 : grades.reduce((a, b) => a + b) / grades.length;

  double get median {
    if (grades.isEmpty) return 0;
    final sorted = [...grades]..sort();
    final mid = sorted.length ~/ 2;
    if (sorted.length.isOdd) return sorted[mid].toDouble();
    return (sorted[mid - 1] + sorted[mid]) / 2;
  }

  int? get minGrade =>
      grades.isEmpty ? null : grades.reduce((a, b) => a < b ? a : b);

  int? get maxGrade =>
      grades.isEmpty ? null : grades.reduce((a, b) => a > b ? a : b);

  String get level {
    if (grades.isEmpty) return 'нет оценок';
    if (average >= 90) return 'отлично';
    if (average >= 75) return 'хорошо';
    if (average >= 60) return 'удовлетворительно';
    return 'нужно подтянуть';
  }

  Student copyWith({List<int>? grades}) {
    return Student(
      id: id,
      name: name,
      group: group,
      grades: grades ?? this.grades,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Student && other.id == id);

  @override
  int get hashCode => id.hashCode;
}

/// Демонстрационные студенты группы 23.316 и соседних групп.
const demoStudents = <Student>[
  Student(
    id: 1,
    name: 'Нургазина Дильназ',
    group: '23.316',
    grades: [95, 88, 100, 92, 90, 97],
  ),
  Student(
    id: 2,
    name: 'Студент А',
    group: '23.316',
    grades: [70, 65, 80, 74, 71],
  ),
  Student(
    id: 3,
    name: 'Студент Б',
    group: '23.316',
    grades: [55, 60, 58, 62, 49],
  ),
  Student(
    id: 4,
    name: 'Студент В',
    group: '23.317',
    grades: [82, 79, 85, 88],
  ),
  Student(
    id: 5,
    name: 'Студент Г',
    group: '23.316',
    grades: [91, 94, 89, 93],
  ),
  Student(
    id: 6,
    name: 'Студент Д',
    group: '23.317',
    grades: [67, 72, 69, 75, 70],
  ),
  Student(
    id: 7,
    name: 'Студент Е',
    group: '23.316',
    grades: [84, 86, 81, 90, 87],
  ),
  Student(
    id: 8,
    name: 'Студент Ж',
    group: '23.317',
    grades: [45, 52, 58, 50],
  ),
];
