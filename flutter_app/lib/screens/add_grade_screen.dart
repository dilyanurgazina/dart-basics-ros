// Вкладка "Оценка": выбор студента, слайдер и поле ввода оценки,
// сохранение с обновлением статистики и графиков.

import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';

class AddGradeScreen extends StatefulWidget {
  final AppState state;

  const AddGradeScreen({super.key, required this.state});

  @override
  State<AddGradeScreen> createState() => _AddGradeScreenState();
}

class _AddGradeScreenState extends State<AddGradeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _gradeController = TextEditingController(text: '85');
  int? _studentId;
  double _grade = 85;

  @override
  void dispose() {
    _gradeController.dispose();
    super.dispose();
  }

  void _setGrade(double value) {
    setState(() {
      _grade = value;
      _gradeController.text = value.round().toString();
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_studentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Выберите студента')),
      );
      return;
    }
    final grade = int.parse(_gradeController.text);
    widget.state.addGrade(_studentId!, grade);
    final student = widget.state.findById(_studentId!);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Оценка $grade добавлена: ${student?.name}. '
          'Средний балл: ${student?.average.toStringAsFixed(1)}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final students = widget.state.students;
        if (_studentId != null &&
            !students.any((s) => s.id == _studentId)) {
          _studentId = null;
        }
        final selected = _studentId == null
            ? null
            : widget.state.findById(_studentId!);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.headerGradient,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Row(
                children: [
                  Icon(Icons.grade, color: Colors.white, size: 32),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Новая оценка',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<int>(
                        initialValue: _studentId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Студент',
                          prefixIcon: Icon(Icons.person),
                        ),
                        items: [
                          for (final s in students)
                            DropdownMenuItem(
                              value: s.id,
                              child: Text(
                                '${s.name} · ${s.group}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (v) => setState(() => _studentId = v),
                        validator: (v) =>
                            v == null ? 'Выберите студента' : null,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          const Text(
                            'Оценка',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.levelColor(_grade),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${_grade.round()}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _grade,
                        min: 0,
                        max: 100,
                        divisions: 100,
                        label: '${_grade.round()}',
                        onChanged: _setGrade,
                      ),
                      TextFormField(
                        controller: _gradeController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Оценка числом 0-100',
                          prefixIcon: Icon(Icons.pin),
                        ),
                        onChanged: (v) {
                          final n = int.tryParse(v);
                          if (n != null && n >= 0 && n <= 100) {
                            setState(() => _grade = n.toDouble());
                          }
                        },
                        validator: (v) {
                          final n = int.tryParse(v ?? '');
                          if (n == null || n < 0 || n > 100) {
                            return 'Введите число от 0 до 100';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: _save,
                        icon: const Icon(Icons.save),
                        label: const Text('Сохранить оценку'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (selected != null) ...[
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.levelColor(selected.average),
                    child: Text(
                      selected.grades.isEmpty
                          ? '-'
                          : selected.average.toStringAsFixed(0),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(selected.name),
                  subtitle: Text(
                    'Сейчас: средний балл '
                    '${selected.average.toStringAsFixed(1)}, '
                    'оценок: ${selected.grades.length}',
                  ),
                  trailing: Chip(label: Text(selected.level)),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
