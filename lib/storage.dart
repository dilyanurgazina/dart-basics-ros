// Хранилище журнала в JSON-файле.
//
// Темы курса: асинхронность (Future, async/await), работа с файлами
// (dart:io), кодирование JSON (dart:convert), обработка ошибок.

import 'dart:convert';
import 'dart:io';

import 'models.dart';

class JsonStorage {
  final String path;

  const JsonStorage(this.path);

  /// Сохранить журнал в файл. Создаёт папку, если её нет.
  Future<void> save(GradeBook book) async {
    final file = File(path);
    await file.parent.create(recursive: true);
    const encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(encoder.convert(book.toJson()));
  }

  /// Загрузить журнал из файла.
  ///
  /// Если файла нет, возвращает пустой журнал. Если файл повреждён,
  /// бросает [AppException] с понятным сообщением.
  Future<GradeBook> load() async {
    final file = File(path);
    if (!await file.exists()) {
      return GradeBook();
    }
    try {
      final text = await file.readAsString();
      final json = jsonDecode(text) as Map<String, dynamic>;
      return GradeBook.fromJson(json);
    } on FormatException catch (e) {
      throw AppException('Файл $path повреждён: ${e.message}');
    }
  }
}
