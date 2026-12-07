// Модели данных проекта: студенты, курсы, журнал оценок.
//
// Темы курса Stepik 127625, которые здесь применяются:
// - классы и конструкторы (обычные, именованные, фабричные);
// - наследование и абстрактные классы;
// - геттеры, сеттеры и переопределение методов;
// - null safety: nullable-типы, операторы ?? и ?.;
// - коллекции List, Map, Set;
// - сериализация в JSON и обратно (toJson / fromJson);
// - собственные исключения;
// - расширения (extension methods).

/// Базовое исключение приложения.
class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => 'AppException: $message';
}

/// Ошибка валидации входных данных.
class ValidationException extends AppException {
  const ValidationException(super.message);
}

/// Ошибка: запись не найдена.
class NotFoundException extends AppException {
  const NotFoundException(super.message);
}

/// Абстрактная сущность с идентификатором.
abstract class Entity {
  final int id;
  const Entity(this.id);
}

/// Студент: имя, группа, почта и список оценок.
class Student extends Entity {
  final String name;
  final String group;
  final String email;
  final List<int> _grades;

  Student({
    required int id,
    required this.name,
    required this.group,
    required this.email,
    List<int> grades = const [],
  })  : _grades = List.of(grades),
        super(id);

  /// Оценки студента (неизменяемая копия).
  List<int> get grades => List.unmodifiable(_grades);

  /// Средний балл. Для пустого списка возвращает 0.
  double get average =>
      _grades.isEmpty ? 0 : _grades.reduce((a, b) => a + b) / _grades.length;

  /// Минимальная оценка или null, если оценок нет.
  int? get minGrade =>
      _grades.isEmpty ? null : _grades.reduce((a, b) => a < b ? a : b);

  /// Максимальная оценка или null, если оценок нет.
  int? get maxGrade =>
      _grades.isEmpty ? null : _grades.reduce((a, b) => a > b ? a : b);

  /// Уровень успеваемости по среднему баллу.
  String get level {
    if (_grades.isEmpty) return 'нет оценок';
    if (average >= 90) return 'отлично';
    if (average >= 75) return 'хорошо';
    if (average >= 60) return 'удовлетворительно';
    return 'нужно подтянуть';
  }

  /// Добавить оценку. Оценка должна быть от 0 до 100.
  void addGrade(int grade) {
    if (grade < 0 || grade > 100) {
      throw ValidationException('Оценка должна быть от 0 до 100: $grade');
    }
    _grades.add(grade);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'group': group,
        'email': email,
        'grades': _grades,
      };

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] as int,
      name: json['name'] as String,
      group: json['group'] as String,
      email: json['email'] as String,
      grades: (json['grades'] as List).map((e) => e as int).toList(),
    );
  }

  @override
  String toString() =>
      '#$id $name (гр. $group, $email): средний балл '
      '${average.toStringAsFixed(1)} - $level';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Student && other.id == id);

  @override
  int get hashCode => id.hashCode;
}

/// Учебный курс.
class Course extends Entity {
  final String title;
  final String platform;
  final bool completed;

  const Course({
    required int id,
    required this.title,
    required this.platform,
    this.completed = false,
  }) : super(id);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'platform': platform,
        'completed': completed,
      };

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as int,
      title: json['title'] as String,
      platform: json['platform'] as String,
      completed: json['completed'] as bool,
    );
  }

  @override
  String toString() =>
      '$title ($platform) - ${completed ? 'пройден' : 'в процессе'}';
}

/// Журнал: студенты и курсы одного семестра.
class GradeBook {
  final List<Student> students;
  final List<Course> courses;

  GradeBook({List<Student>? students, List<Course>? courses})
      : students = students ?? [],
        courses = courses ?? [];

  Map<String, dynamic> toJson() => {
        'students': students.map((s) => s.toJson()).toList(),
        'courses': courses.map((c) => c.toJson()).toList(),
      };

  factory GradeBook.fromJson(Map<String, dynamic> json) {
    return GradeBook(
      students: (json['students'] as List)
          .map((e) => Student.fromJson(e as Map<String, dynamic>))
          .toList(),
      courses: (json['courses'] as List)
          .map((e) => Course.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Расширение для списка оценок: медиана.
extension GradeStats on List<int> {
  double get median {
    if (isEmpty) return 0;
    final sorted = [...this]..sort();
    final mid = sorted.length ~/ 2;
    if (sorted.length.isOdd) return sorted[mid].toDouble();
    return (sorted[mid - 1] + sorted[mid]) / 2;
  }
}
