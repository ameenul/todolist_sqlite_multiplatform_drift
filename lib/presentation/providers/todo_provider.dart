import 'package:flutter/foundation.dart';

import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';

enum TodoFilter {
  all,
  active,
  completed,
}

class TodoProvider extends ChangeNotifier {
  TodoProvider(this._repository)
      : _todosStream = _repository.watchTodos();

  final TodoRepository _repository;
  final Stream<List<Todo>> _todosStream;

  TodoFilter _filter = TodoFilter.all;
  bool _isSaving = false;
  String? _errorMessage;

  Stream<List<Todo>> get todosStream => _todosStream;

  TodoFilter get filter => _filter;

  bool get isSaving => _isSaving;

  String? get errorMessage => _errorMessage;

  void changeFilter(TodoFilter newFilter) {
    if (_filter == newFilter) {
      return;
    }

    _filter = newFilter;
    notifyListeners();
  }

  List<Todo> applyFilter(List<Todo> todos) {
    switch (_filter) {
      case TodoFilter.all:
        return todos;
      case TodoFilter.active:
        return todos
            .where((todo) => !todo.isDone)
            .toList(growable: false);
      case TodoFilter.completed:
        return todos
            .where((todo) => todo.isDone)
            .toList(growable: false);
    }
  }

  Future<bool> addTodo(String title) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.addTodo(title);
      return true;
    } on ArgumentError catch (error) {
      _errorMessage = error.message?.toString() ??
          'Todo gagal disimpan.';
      return false;
    } catch (_) {
      _errorMessage = 'Todo gagal disimpan.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> toggleTodo(Todo todo) async {
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.toggleTodo(todo);
    } catch (_) {
      _errorMessage = 'Status Todo gagal diubah.';
      notifyListeners();
    }
  }

  Future<void> deleteTodo(int id) async {
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteTodo(id);
    } catch (_) {
      _errorMessage = 'Todo gagal dihapus.';
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage == null) {
      return;
    }

    _errorMessage = null;
    notifyListeners();
  }
}
