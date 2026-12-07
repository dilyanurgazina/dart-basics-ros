// Сервис учёта успеваемости: CRUD-операции и статистика.
//
// Темы курса: функции высшего порядка (where, map, sort),
// замыкания, обобщённые типы (generics), обработка ошибок.

import 'models.dart';
import 'utils.dart';

/// Результат статистического отчёта по группе.
class GroupStatistics {
  final int studentCount;
  final double groupAverage;
  final double groupMedian;
  final int excellentCount;
  final int atRiskCount;

  const GroupStatistics({
    required this.studentCount,
    required this.groupAverage,
    required this.groupMedian,
    required this.excellentCount,
    required this.atRiskCount,
  });

  @override
  String toString() =>
      'Студентов: $studentCount, средний балл группы: '
      '${groupAverage.toStringAsFixed(1)}, медиана: '
      '${groupMedian.toStringAsFixed(1)}, отличников: $excellentCount, '
      'в зоне риска: $atRiskCount';
}

class GradeService {
  final GradeBook _book;
  int _nextStudentId;

  GradeService(this._book)
      : _nextStudentId = _book.students.isEmpty
            ? 1
            : _book.students.map((s) => s.id).reduce((a, b) => a > b ? a : b) +
                1;

  List<Student> get students => List.unmodifiable(_book.students);
  List<Course> get courses => List.unmodifiable(_book.courses);

  /// Добавить студента. Имя, группа и почта проверяются валидаторами.
  Student addStudent({
    required String name,
    required String group,
    required String email,
  }) {
    Validators.requireNonEmpty(name, 'Имя');
    Validators.requireNonEmpty(group, 'Группа');
    Validators.requireEmail(email);
    if (_book.students.any((s) => s.email == email)) {
      throw ValidationException('Студент с почтой $email уже существует');
    }
    final student = Student(
      id: _nextStudentId++,
      name: name.trim(),
      group: group.trim(),
      email: email.trim(),
    );
    _book.students.add(student);
    return student;
  }

  /// Найти студента по id. Бросает [NotFoundException], если нет.
  Student findById(int id) {
    for (final s in _book.students) {
      if (s.id == id) return s;
    }
    throw NotFoundException('Студент с id=$id не найден');
  }

  /// Найти студента по части имени (без учёта регистра) или вернуть null.
  Student? findByName(String query) {
    final q = query.toLowerCase();
    for (final s in _book.students) {
      if (s.name.toLowerCase().contains(q)) return s;
    }
    return null;
  }

  /// Добавить оценку студенту по id.
  void addGrade(int studentId, int grade) {
    findById(studentId).addGrade(grade);
  }

  /// Удалить студента по id.
  void removeStudent(int id) {
    final student = findById(id);
    _book.students.remove(student);
  }

  /// Студенты со средним баллом не ниже порога, по убыванию балла.
  List<Student> topStudents(double threshold) {
    final result =
        _book.students.where((s) => s.average >= threshold).toList();
    result.sort((a, b) => b.average.compareTo(a.average));
    return result;
  }

  /// Студенты группы, отсортированные по фамилии (имени).
  List<Student> studentsOfGroup(String group) {
    final result = _book.students.where((s) => s.group == group).toList();
    result.sort((a, b) => a.name.compareTo(b.name));
    return result;
  }

  /// Распределение оценок по диапазонам: 90-100, 75-89, 60-74, 0-59.
  Map<String, int> gradeDistribution() {
    final result = <String, int>{
      '90-100': 0,
      '75-89': 0,
      '60-74': 0,
      '0-59': 0,
    };
    for (final s in _book.students) {
      for (final g in s.grades) {
        if (g >= 90) {
          result['90-100'] = result['90-100']! + 1;
        } else if (g >= 75) {
          result['75-89'] = result['75-89']! + 1;
        } else if (g >= 60) {
          result['60-74'] = result['60-74']! + 1;
        } else {
          result['0-59'] = result['0-59']! + 1;
        }
      }
    }
    return result;
  }

  /// Сводная статистика по всем студентам.
  GroupStatistics statistics() {
    final allGrades = <int>[];
    for (final s in _book.students) {
      allGrades.addAll(s.grades);
    }
    final averages = _book.students.map((s) => s.average).toList();
    final groupAverage = averages.isEmpty
        ? 0.0
        : averages.reduce((a, b) => a + b) / averages.length;
    return GroupStatistics(
      studentCount: _book.students.length,
      groupAverage: groupAverage,
      groupMedian: allGrades.median,
      excellentCount: _book.students.where((s) => s.average >= 90).length,
      atRiskCount:
          _book.students.where((s) => s.grades.isNotEmpty && s.average < 60).length,
    );
  }

  /// Имитация асинхронной загрузки курсов (как запрос к API).
  Future<List<Course>> loadCoursesFromApi() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _book.courses;
  }
}
