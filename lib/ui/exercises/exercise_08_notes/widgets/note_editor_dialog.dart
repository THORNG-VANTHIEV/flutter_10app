import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/input_validators.dart';

class NoteEditorDialog extends StatefulWidget {
  const NoteEditorDialog({this.initialContent = '', super.key});

  final String initialContent;

  @override
  State<NoteEditorDialog> createState() => _NoteEditorDialogState();
}

class _NoteEditorDialogState extends State<NoteEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  bool get _isEditing => widget.initialContent.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialContent);
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_controller.text.trim());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      iconPadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      icon: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.primary, colors.tertiary],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.2),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Icon(
          _isEditing ? Icons.edit_note_rounded : Icons.note_add_rounded,
          color: colors.onPrimary,
          size: 30,
        ),
      ),
      title: Text(
        _isEditing ? 'Edit your note' : 'Capture a new idea',
        style: Theme.of(
          context,
        ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
      ),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isEditing
                    ? 'Refine your thoughts and save the latest version.'
                    : 'Write down a thought before it slips away.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.large),
              TextFormField(
                key: const Key('note_content_input'),
                controller: _controller,
                autofocus: true,
                minLines: 6,
                maxLines: 10,
                maxLength: 1000,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Your note',
                  hintText: 'Start writing here…',
                  alignLabelWithHint: true,
                  filled: true,
                  fillColor: colors.surfaceContainerLow,
                ),
                validator: (value) => InputValidators.requiredText(
                  value,
                  fieldName: 'Note content',
                ),
              ),
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          key: const Key('note_save'),
          onPressed: _save,
          icon: const Icon(Icons.check_rounded),
          label: Text(_isEditing ? 'Save changes' : 'Create note'),
        ),
      ],
    );
  }
}
