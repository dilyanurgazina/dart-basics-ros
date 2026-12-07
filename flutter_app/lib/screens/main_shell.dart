// Главная оболочка после входа: BottomNavigationBar на 4 вкладки
// (Главная, Студенты, Оценка, Профиль) с сохранением состояния вкладок.

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../state/app_state.dart';
import 'add_grade_screen.dart';
import 'dashboard_screen.dart';
import 'profile_screen.dart';
import 'students_screen.dart';

class MainShell extends StatefulWidget {
  final AppState state;
  final AuthService authService;

  const MainShell({super.key, required this.state, required this.authService});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _titles = ['Главная', 'Студенты', 'Оценка', 'Профиль'];

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(state: widget.state),
      StudentsScreen(state: widget.state),
      AddGradeScreen(state: widget.state),
      ProfileScreen(state: widget.state, authService: widget.authService),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.04, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: IndexedStack(
          key: ValueKey(_index),
          index: _index,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Главная',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Студенты',
          ),
          NavigationDestination(
            icon: Icon(Icons.grade_outlined),
            selectedIcon: Icon(Icons.grade),
            label: 'Оценка',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }
}
