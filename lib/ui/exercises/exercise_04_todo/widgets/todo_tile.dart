import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../models/todo_item.dart';

class TodoTile extends StatelessWidget {
  const TodoTile({
    required this.todo,
    required this.accentColor,
    required this.onChanged,
    super.key,
  });

  final TodoItem todo;
  final Color accentColor;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onChanged(!todo.isCompleted),
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: accentColor.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Checkbox(
                value: todo.isCompleted,
                onChanged: onChanged,
                activeColor: accentColor,
                checkColor: colors.surface,
                side: BorderSide(color: accentColor, width: 1.8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(width: AppSpacing.small),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todo.title,
                      style: textTheme.titleMedium?.copyWith(
                        decoration: todo.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        decorationColor: colors.onSurfaceVariant,
                        color: todo.isCompleted
                            ? colors.onSurfaceVariant
                            : colors.onSurface,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accentColor,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          todo.isCompleted ? 'Completed' : 'In progress',
                          style: textTheme.labelMedium?.copyWith(
                            color: accentColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.small),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  todo.isCompleted
                      ? Icons.task_alt_rounded
                      : Icons.schedule_rounded,
                  size: 20,
                  color: accentColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
