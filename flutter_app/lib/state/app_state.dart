// Состояние приложения на ChangeNotifier: студенты, тема, пользователь.
// Добавление студента или оценки сразу обновляет статистику и графики
// на всех вкладках через notifyListeners().

import 'package:flutter/material.dart';

import '../models/student.dart';

class AppState extends ChangeNotifier {
  AppState({List<Student>? students})
      : _students = List.of(students ?? demoStudents);

  final List<Student> _students;
  ThemeMode _themeMode = ThemeMode.light;
  String _userName = '';
  String _userEmail = '';

  List<Student> get students => List.unmodifiable(_students);
  ThemeMode get themeMode => _themeMode;
  String get userName => _userName;
  String get userEmail => _userEmail;

  int get _nextId =>
      _students.isEmpty ? 1 : _students.map((s) => s.id).reduce((a, b) => a > b ? a : b) + 1;

  void setUser({required String name, required String email}) {
    _userName = name;
    _userEmail = email;
    notifyListeners();
  }

  void toggleTheme(bool dark) {
    _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  /// Добавить студента. Возвращает созданного студента.
  Student addStudent({required String name, required String group}) {
    final student = Student(
      id: _nextId,
      name: name.trim(),
      group: group.trim(),
      grades: const [],
    );
    _students.add(student);
    notifyListeners();
    return student;
  }

  /// Добавить оценку студенту. Оценка должна быть от 0 до 100.
  void addGrade(int studentId, int grade) {
    if (grade < 0 || grade > 100) {
      throw ArgumentError('Оценка должна быть от 0 до 100: $grade');
    }
    final index = _students.indexWhere((s) => s.id == studentId);
    if (index < 0) return;
    final s = _students[index];
    _students[index] = s.copyWith(grades: [...s.grades, grade]);
    notifyListeners();
  }

  void removeStudent(int studentId) {
    _students.removeWhere((s) => s.id == studentId);
    notifyListeners();
  }

  Student? findById(int id) {
    for (final s in _students) {
      if (s.id == id) return s;
    }
    return null;
  }

  // --- Статистика ---

  int get studentCount => _students.length;

  double get groupAverage {
    final withGrades = _students.where((s) => s.grades.isNotEmpty).toList();
    if (withGrades.isEmpty) return 0;
    return withGrades.map((s) => s.average).reduce((a, b) => a + b) /
        withGrades.length;
  }

  int get excellentCount => _students.where((s) => s.average >= 90).length;

  int get atRiskCount =>
      _students.where((s) => s.grades.isNotEmpty && s.average < 60).length;

  /// Распределение всех оценок по диапазонам: 90-100, 75-89, 60-74, 0-59.
  Map<String, int> get gradeDistribution {
    final result = <String, int>{'90-100': 0, '75-89': 0, '60-74': 0, '0-59': 0};
    for (final s in _students) {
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

  /// Количество студентов по уровням успеваемости.
  Map<String, int> get levelCounts {
    final result = <String, int>{
      'отлично': 0,
      'хорошо': 0,
      'удовлетворительно': 0,
      'нужно подтянуть': 0,
    };
    for (final s in _students) {
      if (s.grades.isEmpty) continue;
      result[s.level] = (result[s.level] ?? 0) + 1;
    }
    return result;
  }

  /// Студенты, отсортированные по среднему баллу по убыванию.
  List<Student> get ranked {
    final result = [..._students];
    result.sort((a, b) => b.average.compareTo(a.average));
    return result;
  }
}
