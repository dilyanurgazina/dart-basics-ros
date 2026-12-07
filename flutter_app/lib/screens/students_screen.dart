// Вкладка "Студенты": поиск, анимированный список карточек,
// добавление студента через диалог, удаление свайпом с подтверждением,
// переход к деталям студента.

import 'package:flutter/material.dart';

import '../models/student.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'student_detail_screen.dart';

class StudentsScreen extends StatefulWidget {
  final AppState state;

  const StudentsScreen({super.key, required this.state});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Student> get _filtered {
    final all = widget.state.students;
    if (_query.trim().isEmpty) return all;
    final q = _query.toLowerCase();
    return all
        .where((s) =>
            s.name.toLowerCase().contains(q) || s.group.contains(q))
        .toList();
  }

  Future<void> _showAddDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final groupController = TextEditingController(text: '23.316');
    final added = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Новый студент'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Имя',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().length < 2)
                          ? 'Введите имя'
                          : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: groupController,
                  decoration: const InputDecoration(
                    labelText: 'Группа',
                    prefixIcon: Icon(Icons.groups),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty)
                          ? 'Введите группу'
                          : null,
                ),
              ],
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
                widget.state.addStudent(
                  name: nameController.text,
                  group: groupController.text,
                );
                Navigator.of(context).pop(true);
              },
              child: const Text('Добавить'),
            ),
          ],
        );
      },
    );
    if (added == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Студент добавлен')),
      );
    }
  }

  Future<bool> _confirmDelete(Student student) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить студента?'),
        content: Text('${student.name} будет удалён из журнала.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final students = _filtered;
        return Scaffold(
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Поиск по имени или группе',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          ),
                  ),
                ),
              ),
              Expanded(
                child: students.isEmpty
                    ? const Center(
                        child: Text('Студенты не найдены'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: students.length,
                        itemBuilder: (context, index) {
                          final student = students[index];
                          return _AnimatedStudentCard(
                            index: index,
                            child: Dismissible(
                              key: ValueKey('student-${student.id}'),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                decoration: BoxDecoration(
                                  color: AppColors.red,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                ),
                              ),
                              confirmDismiss: (_) => _confirmDelete(student),
                              onDismissed: (_) {
                                widget.state.removeStudent(student.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('${student.name} удалён'),
                                  ),
                                );
                              },
                              child: Card(
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  leading: Hero(
                                    tag: 'avatar-${student.id}',
                                    child: CircleAvatar(
                                      radius: 24,
                                      backgroundColor:
                                          AppColors.levelColor(student.average),
                                      child: Text(
                                        student.grades.isEmpty
                                            ? '-'
                                            : student.average.toStringAsFixed(0),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    student.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Группа ${student.group} · '
                                    'оценок: ${student.grades.length}',
                                  ),
                                  trailing: Chip(
                                    label: Text(student.level),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => StudentDetailScreen(
                                          state: widget.state,
                                          studentId: student.id,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showAddDialog,
            icon: const Icon(Icons.person_add),
            label: const Text('Студент'),
          ),
        );
      },
    );
  }
}

/// Карточка с каскадной анимацией появления: сдвиг снизу и затухание,
/// задержка зависит от индекса в списке.
class _AnimatedStudentCard extends StatelessWidget {
  final int index;
  final Widget child;

  const _AnimatedStudentCard({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + index * 70),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, 24 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: child,
      ),
    );
  }
}
