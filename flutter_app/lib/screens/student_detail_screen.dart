// Экран деталей студента: Hero-аватар, оценки, средний балл,
// мини-график оценок и быстрое добавление оценки.

import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/charts.dart';

class StudentDetailScreen extends StatelessWidget {
  final AppState state;
  final int studentId;

  const StudentDetailScreen({
    super.key,
    required this.state,
    required this.studentId,
  });

  Future<void> _showAddGradeDialog(BuildContext context) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final added = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Добавить оценку'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Оценка 0-100',
                prefixIcon: Icon(Icons.grade),
              ),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                if (n == null || n < 0 || n > 100) {
                  return 'Введите число от 0 до 100';
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                state.addGrade(studentId, int.parse(controller.text));
                Navigator.of(context).pop(true);
              },
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );
    if (added == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Оценка добавлена')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final student = state.findById(studentId);
        if (student == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Студент')),
            body: const Center(child: Text('Студент не найден')),
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text(student.name)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.headerGradient,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Hero(
                      tag: 'avatar-${student.id}',
                      child: CircleAvatar(
                        radius: 34,
                        backgroundColor: Colors.white24,
                        child: Text(
                          student.grades.isEmpty
                              ? '-'
                              : student.average.toStringAsFixed(0),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Группа ${student.group} · ${student.level}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _Metric(
                      label: 'Средний балл',
                      value: student.average.toStringAsFixed(1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Metric(
                      label: 'Медиана',
                      value: student.median.toStringAsFixed(1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Metric(
                      label: 'Оценок',
                      value: '${student.grades.length}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Динамика оценок',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GradesLineChart(grades: student.grades),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Все оценки',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (student.grades.isEmpty)
                        const Text('Оценок пока нет')
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final g in student.grades)
                              Chip(
                                label: Text('$g'),
                                backgroundColor: AppColors.levelColor(
                                  g.toDouble(),
                                ).withValues(alpha: 0.15),
                                side: BorderSide(
                                  color: AppColors.levelColor(g.toDouble()),
                                ),
                              ),
                          ],
                        ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 16,
                        runSpacing: 4,
                        children: [
                          Text(
                            'Минимум: ${student.minGrade ?? '-'}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Text(
                            'Максимум: ${student.maxGrade ?? '-'}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => _showAddGradeDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Добавить оценку'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;

  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
