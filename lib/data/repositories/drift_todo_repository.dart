import 'package:drift/drift.dart';

import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';
import '../local/app_database.dart';

class DriftTodoRepository implements TodoRepository {
  DriftTodoRepository(this._database);

  final AppDatabase _database;

  @override
  Stream<List<Todo>> watchTodos() {
    final query = _database.select(_database.todoItems)
      ..orderBy([
        (table) => OrderingTerm(
              expression: table.createdAt,
              mode: OrderingMode.desc,
            ),
      ]);

    return query.watch().map(
          (rows) => rows
              .map(_toEntity)
              .toList(growable: false),
        );
  }

  @override
  Future<void> addTodo(String title) async {
    final cleanedTitle = title.trim();

    if (cleanedTitle.isEmpty) {
      throw ArgumentError('Judul Todo tidak boleh kosong.');
    }

    await _database.into(_database.todoItems).insert(
          TodoItemsCompanion.insert(
            title: cleanedTitle,
            createdAt: DateTime.now().toUtc(),
          ),
        );
  }

  @override
  Future<void> toggleTodo(Todo todo) async {
    await (_database.update(_database.todoItems)
          ..where((table) => table.id.equals(todo.id)))
        .write(
      TodoItemsCompanion(
        isDone: Value(!todo.isDone),
      ),
    );
  }

  @override
  Future<void> deleteTodo(int id) async {
    await (_database.delete(_database.todoItems)
          ..where((table) => table.id.equals(id)))
        .go();
  }

  Todo _toEntity(TodoItem row) {
    return Todo(
      id: row.id,
      title: row.title,
      isDone: row.isDone,
      createdAt: row.createdAt,
    );
  }
}
