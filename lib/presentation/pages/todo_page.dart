import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/todo.dart';
import '../providers/todo_provider.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final TextEditingController _titleController =
      TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _submitTodo() async {
    final provider = context.read<TodoProvider>();

    final success = await provider.addTodo(
      _titleController.text,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      _titleController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TodoProvider>();
    final todoStream = context.read<TodoProvider>().todosStream;
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('Todo Drift'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding =
                constraints.maxWidth < 600 ? 16.0 : 24.0;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 960,
                ),
                child: StreamBuilder<List<Todo>>(
                  stream: todoStream,
                  builder: (context, snapshot) {
                    final allTodos = snapshot.data ?? [];
                    final visibleTodos =
                        provider.applyFilter(allTodos);

                    return CustomScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            16,
                            horizontalPadding,
                            0,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Daftar Tugas',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Drift reactive + Provider',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium,
                                ),
                                const SizedBox(height: 16),
                                _TodoInputCard(
                                  controller: _titleController,
                                  onSubmit: _submitTodo,
                                ),
                                const SizedBox(height: 16),
                                _FilterBar(
                                  selectedFilter: provider.filter,
                                  onChanged: provider.changeFilter,
                                ),
                                const SizedBox(height: 16),
                                _TodoSummary(
                                  todos: allTodos,
                                ),
                                if (provider.errorMessage != null) ...[
                                  const SizedBox(height: 12),
                                  _ErrorMessage(
                                    message: provider.errorMessage!,
                                    onClose: provider.clearError,
                                  ),
                                ],
                                const SizedBox(height: 16),
                              ],
                            ),
                          ),
                        ),
                        if (snapshot.hasError)
                          const SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                              child: Text(
                                'Todo gagal dimuat.',
                              ),
                            ),
                          )
                        else if (!snapshot.hasData)
                          const SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else if (visibleTodos.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                              child: Text(
                                provider.filter == TodoFilter.all
                                    ? 'Belum ada Todo.'
                                    : 'Tidak ada Todo pada filter ini.',
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(
                              horizontalPadding,
                              0,
                              horizontalPadding,
                              24 + keyboardHeight,
                            ),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final todo = visibleTodos[index];

                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: 8,
                                    ),
                                    child: _TodoTile(todo: todo),
                                  );
                                },
                                childCount: visibleTodos.length,
                              ),
                            ),
                          )
                      ],
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TodoInputCard extends StatelessWidget {
  const _TodoInputCard({
    required this.controller,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final Future<void> Function() onSubmit;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TodoProvider>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final input = TextField(
              controller: controller,
              enabled: !provider.isSaving,
              textInputAction: TextInputAction.done,
              onChanged: (_) {
                context.read<TodoProvider>().clearError();
              },
              onSubmitted: (_) {
                onSubmit();
              },
              decoration: const InputDecoration(
                labelText: 'Tulis tugas baru',
                hintText: 'Contoh: Belajar Drift',
                prefixIcon: Icon(Icons.add_task_outlined),
                border: OutlineInputBorder(),
              ),
            );

            final button = SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: provider.isSaving
                    ? null
                    : () {
                        onSubmit();
                      },
                icon: provider.isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.add),
                label: Text(
                  provider.isSaving
                      ? 'Menyimpan'
                      : 'Tambah',
                ),
              ),
            );

            if (constraints.maxWidth >= 600) {
              return Row(
                children: [
                  Expanded(child: input),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 140,
                    child: button,
                  ),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                input,
                const SizedBox(height: 12),
                button,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selectedFilter,
    required this.onChanged,
  });

  final TodoFilter selectedFilter;
  final ValueChanged<TodoFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: const Text('Semua'),
          selected: selectedFilter == TodoFilter.all,
          onSelected: (_) {
            onChanged(TodoFilter.all);
          },
        ),
        ChoiceChip(
          label: const Text('Aktif'),
          selected: selectedFilter == TodoFilter.active,
          onSelected: (_) {
            onChanged(TodoFilter.active);
          },
        ),
        ChoiceChip(
          label: const Text('Selesai'),
          selected: selectedFilter == TodoFilter.completed,
          onSelected: (_) {
            onChanged(TodoFilter.completed);
          },
        ),
      ],
    );
  }
}

class _TodoSummary extends StatelessWidget {
  const _TodoSummary({
    required this.todos,
  });

  final List<Todo> todos;

  @override
  Widget build(BuildContext context) {
    final completedCount =
        todos.where((todo) => todo.isDone).length;

    final activeCount = todos.length - completedCount;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _SummaryChip(
          icon: Icons.list_alt_outlined,
          label: 'Total: ${todos.length}',
        ),
        _SummaryChip(
          icon: Icons.pending_actions_outlined,
          label: 'Aktif: $activeCount',
        ),
        _SummaryChip(
          icon: Icons.task_alt_outlined,
          label: 'Selesai: $completedCount',
        ),
      ],
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({
    required this.message,
    required this.onClose,
  });

  final String message;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.errorContainer,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.only(
          left: 16,
          top: 8,
          right: 4,
          bottom: 8,
        ),
        child: Row(
          children: [
            Expanded(child: Text(message)),
            IconButton(
              onPressed: onClose,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodoTile extends StatelessWidget {
  const _TodoTile({
    required this.todo,
  });

  final Todo todo;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TodoProvider>();

    return Card(
      child: ListTile(
        leading: Checkbox(
          value: todo.isDone,
          onChanged: (_) {
            provider.toggleTodo(todo);
          },
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            decoration: todo.isDone
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: todo.isDone ? Colors.grey : null,
          ),
        ),
        subtitle: Text(
          'Dibuat ${_formatDate(todo.createdAt)}',
        ),
        trailing: IconButton(
          tooltip: 'Hapus Todo',
          onPressed: () {
            provider.deleteTodo(todo.id);
          },
          icon: const Icon(Icons.delete_outline),
        ),
      ),
    );
  }

  String _formatDate(DateTime value) {
    final local = value.toLocal();

    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year}';
  }
}
