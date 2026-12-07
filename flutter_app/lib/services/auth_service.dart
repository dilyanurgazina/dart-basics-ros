// Сервис авторизации: урок 9 курса Stepik 127625 "Авторизация + FireBase".
//
// Основной путь - Firebase Authentication (email + пароль).
// Если Firebase не настроен (нет google-services.json / firebase_options),
// приложение работает через локальный сервис с теми же методами,
// чтобы интерфейс регистрации и входа можно было проверить сразу.

import 'package:firebase_auth/firebase_auth.dart';

/// Результат операции авторизации.
class AuthResult {
  final bool success;
  final String? email;
  final String? error;

  const AuthResult.success(this.email) : success = true, error = null;
  const AuthResult.failure(this.error) : success = false, email = null;
}

/// Общий интерфейс сервиса авторизации.
abstract class AuthService {
  Future<AuthResult> register(String email, String password);
  Future<AuthResult> signIn(String email, String password);
  Future<void> signOut();
  String? get currentEmail;
}

/// Авторизация через Firebase Authentication.
class FirebaseAuthService implements AuthService {
  final FirebaseAuth _auth;

  FirebaseAuthService([FirebaseAuth? auth]) : _auth = auth ?? FirebaseAuth.instance;

  @override
  Future<AuthResult> register(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return AuthResult.success(credential.user?.email);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_message(e.code));
    }
  }

  @override
  Future<AuthResult> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return AuthResult.success(credential.user?.email);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_message(e.code));
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  String? get currentEmail => _auth.currentUser?.email;

  String _message(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Пользователь с такой почтой уже зарегистрирован';
      case 'invalid-email':
        return 'Некорректный адрес почты';
      case 'weak-password':
        return 'Пароль слишком простой, минимум 6 символов';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Неверная почта или пароль';
      default:
        return 'Ошибка авторизации: $code';
    }
  }
}

/// Локальная авторизация для запуска без настроенного Firebase.
/// Пользователи хранятся в памяти на время работы приложения.
class LocalAuthService implements AuthService {
  final Map<String, String> _users = {};
  String? _currentEmail;

  @override
  Future<AuthResult> register(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final key = email.trim().toLowerCase();
    if (_users.containsKey(key)) {
      return const AuthResult.failure(
        'Пользователь с такой почтой уже зарегистрирован',
      );
    }
    if (password.length < 6) {
      return const AuthResult.failure(
        'Пароль слишком простой, минимум 6 символов',
      );
    }
    _users[key] = password;
    _currentEmail = key;
    return AuthResult.success(key);
  }

  @override
  Future<AuthResult> signIn(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final key = email.trim().toLowerCase();
    if (_users[key] != password) {
      return const AuthResult.failure('Неверная почта или пароль');
    }
    _currentEmail = key;
    return AuthResult.success(key);
  }

  @override
  Future<void> signOut() async {
    _currentEmail = null;
  }

  @override
  String? get currentEmail => _currentEmail;
}
