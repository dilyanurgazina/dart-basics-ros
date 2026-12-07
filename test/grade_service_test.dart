// Модульные тесты сервиса успеваемости и моделей.
// Запуск: dart test

import 'package:dart_basics_ros/grade_service.dart';
import 'package:dart_basics_ros/models.dart';
import 'package:dart_basics_ros/utils.dart';
import 'package:test/test.dart';

void main() {
  group('Student', () {
    test('средний балл считается корректно', () {
      final s = Student(
        id: 1,
        name: 'Тест',
        group: '23.316',
        email: 'test@uib.kz',
        grades: [80, 90, 100],
      );
      expect(s.average, 90);
      expect(s.level, 'отлично');
      expect(s.minGrade, 80);
      expect(s.maxGrade, 100);
    });

    test('пустой список оценок даёт средний балл 0 и null min/max', () {
      final s = Student(
        id: 2,
        name: 'Без оценок',
        group: '23.316',
        email: 'empty@uib.kz',
      );
      expect(s.average, 0);
      expect(s.minGrade, isNull);
      expect(s.maxGrade, isNull);
      expect(s.level, 'нет оценок');
    });

    test('оценка вне диапазона 0-100 бросает ValidationException', () {
      final s = Student(
        id: 3,
        name: 'Тест',
        group: '23.316',
        email: 't@uib.kz',
      );
      expect(() => s.addGrade(101), throwsA(isA<ValidationException>()));
      expect(() => s.addGrade(-1), throwsA(isA<ValidationException>()));
    });

    test('сериализация JSON туда и обратно сохраняет данные', () {
      final s = Student(
        id: 4,
        name: 'Нургазина Дильназ',
        group: '23.316',
        email: 'dilnaz@uib.kz',
        grades: [95, 88, 100],
      );
      final restored = Student.fromJson(s.toJson());
      expect(restored, s);
      expect(restored.grades, [95, 88, 100]);
      expect(restored.average, s.average);
    });

    test('медиана списка оценок', () {
      expect([80, 90, 100].median, 90);
      expect([70, 80, 90, 100].median, 85);
      expect(<int>[].median, 0);
    });
  });

  group('GradeService', () {
    late GradeService service;

    setUp(() {
      service = GradeService(GradeBook());
    });

    test('добавление студента присваивает последовательные id', () {
      final a = service.addStudent(
        name: 'А',
        group: '23.316',
        email: 'a@uib.kz',
      );
      final b = service.addStudent(
        name: 'Б',
        group: '23.316',
        email: 'b@uib.kz',
      );
      expect(a.id, 1);
      expect(b.id, 2);
      expect(service.students.length, 2);
    });

    test('дубликат почты отклоняется', () {
      service.addStudent(name: 'А', group: '23.316', email: 'a@uib.kz');
      expect(
        () => service.addStudent(name: 'Б', group: '23.316', email: 'a@uib.kz'),
        throwsA(isA<ValidationException>()),
      );
    });

    test('некорректная почта отклоняется', () {
      expect(
        () => service.addStudent(name: 'А', group: '23.316', email: 'не-почта'),
        throwsA(isA<ValidationException>()),
      );
    });

    test('поиск по несуществующему id бросает NotFoundException', () {
      expect(() => service.findById(999), throwsA(isA<NotFoundException>()));
    });

    test('topStudents фильтрует и сортирует по убыванию', () {
      final a = service.addStudent(name: 'А', group: '23.316', email: 'a@uib.kz');
      final b = service.addStudent(name: 'Б', group: '23.316', email: 'b@uib.kz');
      final c = service.addStudent(name: 'В', group: '23.316', email: 'c@uib.kz');
      service.addGrade(a.id, 70);
      service.addGrade(b.id, 95);
      service.addGrade(c.id, 85);

      final top = service.topStudents(80);
      expect(top.map((s) => s.name).toList(), ['Б', 'В']);
    });

    test('статистика группы', () {
      final a = service.addStudent(name: 'А', group: '23.316', email: 'a@uib.kz');
      final b = service.addStudent(name: 'Б', group: '23.316', email: 'b@uib.kz');
      service.addGrade(a.id, 100);
      service.addGrade(b.id, 50);

      final stats = service.statistics();
      expect(stats.studentCount, 2);
      expect(stats.groupAverage, 75);
      expect(stats.excellentCount, 1);
      expect(stats.atRiskCount, 1);
    });

    test('распределение оценок по диапазонам', () {
      final a = service.addStudent(name: 'А', group: '23.316', email: 'a@uib.kz');
      for (final g in [95, 80, 65, 40]) {
        service.addGrade(a.id, g);
      }
      final dist = service.gradeDistribution();
      expect(dist['90-100'], 1);
      expect(dist['75-89'], 1);
      expect(dist['60-74'], 1);
      expect(dist['0-59'], 1);
    });
  });

  group('utils', () {
    test('частота слов', () {
      final freq = wordFrequency('dart flutter dart');
      expect(freq['dart'], 2);
      expect(freq['flutter'], 1);
    });

    test('самое частое слово', () {
      expect(mostFrequentWord('a b a c a'), 'a');
      expect(mostFrequentWord(''), isNull);
    });
  });
}
