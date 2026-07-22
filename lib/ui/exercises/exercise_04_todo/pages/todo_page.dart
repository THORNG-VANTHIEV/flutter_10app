import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/exercise_page_scaffold.dart';
import '../models/todo_item.dart';
import '../widgets/add_todo_dialog.dart';
import '../widgets/todo_tile.dart';

enum _TodoFilter { all, active, completed }

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final List<TodoItem> _todos = [];
  int _nextId = 0;
  _TodoFilter _filter = _TodoFilter.all;

  Future<void> _showAddDialog() async {
    final title = await showDialog<String>(
      context: context,
      builder: (_) => const AddTodoDialog(),
    );
    if (title == null || !mounted) {
      return;
    }

    setState(() {
      _todos.add(
        TodoItem(
          id: 'todo_${DateTime.now().microsecondsSinceEpoch}_${_nextId++}',
          title: title,
        ),
      );
      _filter = _TodoFilter.all;
    });
  }

  void _toggleTodo(TodoItem todo, bool? value) {
    final index = _todos.indexWhere((item) => item.id == todo.id);
    if (index == -1) {
      return;
    }
    setState(() {
      _todos[index] = todo.copyWith(isCompleted: value ?? false);
    });
  }

  void _deleteTodo(TodoItem todo) {
    final index = _todos.indexWhere((item) => item.id == todo.id);
    if (index == -1) {
      return;
    }
    setState(() => _todos.removeAt(index));

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          persist: false,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Text('Deleted “${todo.title}”'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (!mounted) {
                return;
              }
              setState(
                () => _todos.insert(index.clamp(0, _todos.length), todo),
              );
            },
          ),
        ),
      );
  }

  List<TodoItem> get _visibleTodos {
    return switch (_filter) {
      _TodoFilter.all => _todos,
      _TodoFilter.active => _todos.where((todo) => !todo.isCompleted).toList(),
      _TodoFilter.completed =>
        _todos.where((todo) => todo.isCompleted).toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final completedCount = _todos.where((todo) => todo.isCompleted).length;
    final activeCount = _todos.length - completedCount;
    final visibleTodos = _visibleTodos;
    final accentColors = <Color>[
      colors.primary,
      const Color(0xFF00897B),
      const Color(0xFFEF8C00),
      colors.tertiary,
    ];

    return ExercisePageScaffold(
      title: 'My Tasks',
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.medium),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bolt_rounded,
                    size: 17,
                    color: colors.onPrimaryContainer,
                  ),
                  const SizedBox(width: AppSpacing.xSmall),
                  Text(
                    '$activeCount left',
                    key: const Key('todo_active_count'),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('todo_add_button'),
        onPressed: _showAddDialog,
        elevation: 4,
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        shape: const StadiumBorder(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Create task'),
      ),
      body: Column(
        children: [
          _ProgressOverview(
            totalCount: _todos.length,
            completedCount: completedCount,
          ),
          if (_todos.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.medium),
            _TodoFilterBar(
              selectedFilter: _filter,
              onSelected: (filter) => setState(() => _filter = filter),
            ),
          ],
          const SizedBox(height: AppSpacing.medium),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: visibleTodos.isEmpty
                  ? _TodoEmptyState(
                      key: ValueKey('empty_${_filter.name}'),
                      filter: _filter,
                    )
                  : _TodoList(
                      key: ValueKey('list_${_filter.name}'),
                      todos: visibleTodos,
                      allTodos: _todos,
                      accentColors: accentColors,
                      onChanged: _toggleTodo,
                      onDelete: _deleteTodo,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressOverview extends StatelessWidget {
  const _ProgressOverview({
    required this.totalCount,
    required this.completedCount,
  });

  final int totalCount;
  final int completedCount;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final activeCount = totalCount - completedCount;
    final progress = totalCount == 0 ? 0.0 : completedCount / totalCount;
    final percentage = (progress * 100).round();
    final headline = switch ((totalCount, activeCount)) {
      (0, _) => 'Plan your next win',
      (_, 0) => 'Everything is done!',
      (_, 1) => 'One task to go',
      _ => '$activeCount tasks to go',
    };

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primary, colors.tertiary],
        ),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -45,
            top: -55,
            child: _Bubble(
              size: 150,
              color: colors.onPrimary.withValues(alpha: 0.08),
            ),
          ),
          Positioned(
            left: -30,
            bottom: -65,
            child: _Bubble(
              size: 125,
              color: colors.onPrimary.withValues(alpha: 0.06),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.large),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TODAY’S FOCUS',
                            style: textTheme.labelMedium?.copyWith(
                              color: colors.onPrimary.withValues(alpha: 0.78),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.small),
                          Text(
                            headline,
                            key: const Key('todo_progress_headline'),
                            style: textTheme.headlineSmall?.copyWith(
                              color: colors.onPrimary,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.medium),
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: colors.onPrimary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(
                          color: colors.onPrimary.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Icon(
                        totalCount > 0 && activeCount == 0
                            ? Icons.verified_rounded
                            : Icons.auto_awesome_rounded,
                        color: colors.onPrimary,
                        size: 27,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.large),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    key: const Key('todo_progress_indicator'),
                    value: progress,
                    minHeight: 9,
                    backgroundColor: colors.onPrimary.withValues(alpha: 0.18),
                    valueColor: AlwaysStoppedAnimation(colors.onPrimary),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        totalCount == 0
                            ? 'Small steps create big progress.'
                            : '$completedCount of $totalCount completed',
                        key: const Key('todo_progress_label'),
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.onPrimary.withValues(alpha: 0.88),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: colors.onPrimary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$percentage%',
                        style: textTheme.labelLarge?.copyWith(
                          color: colors.onPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _TodoFilterBar extends StatelessWidget {
  const _TodoFilterBar({
    required this.selectedFilter,
    required this.onSelected,
  });

  final _TodoFilter selectedFilter;
  final ValueChanged<_TodoFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: _TodoFilter.values.map((filter) {
          final isSelected = selectedFilter == filter;
          final label = switch (filter) {
            _TodoFilter.all => 'All',
            _TodoFilter.active => 'Active',
            _TodoFilter.completed => 'Done',
          };

          return Expanded(
            child: Semantics(
              button: true,
              selected: isSelected,
              child: InkWell(
                key: Key('todo_filter_${filter.name}'),
                onTap: () => onSelected(filter),
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? colors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: colors.primary.withValues(alpha: 0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: isSelected
                          ? colors.onPrimary
                          : colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TodoList extends StatelessWidget {
  const _TodoList({
    required this.todos,
    required this.allTodos,
    required this.accentColors,
    required this.onChanged,
    required this.onDelete,
    super.key,
  });

  final List<TodoItem> todos;
  final List<TodoItem> allTodos;
  final List<Color> accentColors;
  final void Function(TodoItem todo, bool? value) onChanged;
  final ValueChanged<TodoItem> onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Your tasks',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: AppSpacing.small),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${todos.length}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.onSecondaryContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xSmall),
        Row(
          children: [
            Icon(
              Icons.swipe_left_alt_rounded,
              size: 18,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.xSmall),
            Text(
              'Swipe to delete',
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.small),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.only(top: 4, bottom: 96),
            itemCount: todos.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppSpacing.small),
            itemBuilder: (context, index) {
              final todo = todos[index];
              final originalIndex = allTodos.indexWhere(
                (item) => item.id == todo.id,
              );
              final accent = accentColors[originalIndex % accentColors.length];

              return Dismissible(
                key: ValueKey(todo.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: AppSpacing.large),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [colors.errorContainer, colors.error],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    color: colors.onError,
                  ),
                ),
                onDismissed: (_) => onDelete(todo),
                child: TodoTile(
                  todo: todo,
                  accentColor: accent,
                  onChanged: (value) => onChanged(todo, value),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TodoEmptyState extends StatelessWidget {
  const _TodoEmptyState({required this.filter, super.key});

  final _TodoFilter filter;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (title, message, icon) = switch (filter) {
      _TodoFilter.all => (
        'No tasks yet',
        'Create your first task and turn today’s plans into progress.',
        Icons.playlist_add_check_circle_rounded,
      ),
      _TodoFilter.active => (
        'No active tasks',
        'You are all caught up. Add something new when you are ready.',
        Icons.celebration_rounded,
      ),
      _TodoFilter.completed => (
        'No completed tasks',
        'Finish a task and your accomplishments will appear here.',
        Icons.workspace_premium_rounded,
      ),
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 440),
                padding: const EdgeInsets.all(AppSpacing.large),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            colors.primaryContainer,
                            colors.tertiaryContainer,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Icon(icon, size: 38, color: colors.primary),
                    ),
                    const SizedBox(height: AppSpacing.medium),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.small),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
