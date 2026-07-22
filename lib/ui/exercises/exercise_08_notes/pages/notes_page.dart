import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../../../core/widgets/exercise_page_scaffold.dart';
import '../../../../services/local_storage_service.dart';
import '../models/note.dart';
import '../widgets/note_card.dart';
import '../widgets/note_editor_dialog.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({this.storageService, super.key});

  final LocalStorageService? storageService;

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  late final LocalStorageService _storageService;
  final List<Note> _notes = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  String? _loadError;
  String _searchQuery = '';
  int _nextId = 0;

  @override
  void initState() {
    super.initState();
    _storageService = widget.storageService ?? Get.find<LocalStorageService>();
    _loadNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final stored = await _storageService.readString(StorageKeys.notes);
      if (!mounted) {
        return;
      }
      setState(() {
        _notes
          ..clear()
          ..addAll(stored == null ? const <Note>[] : Note.decodeList(stored));
        _isLoading = false;
      });
    } on Exception {
      if (!mounted) {
        return;
      }
      setState(() {
        _loadError = 'Saved notes could not be loaded.';
        _isLoading = false;
      });
    }
  }

  Future<void> _persistNotes() async {
    final didSave = await _storageService.writeString(
      StorageKeys.notes,
      Note.encodeList(_notes),
    );
    if (!didSave) {
      throw StateError('Notes were not saved.');
    }
  }

  Future<void> _showEditor({Note? note}) async {
    final content = await showDialog<String>(
      context: context,
      builder: (_) => NoteEditorDialog(initialContent: note?.content ?? ''),
    );
    if (content == null || !mounted) {
      return;
    }

    final now = DateTime.now();
    setState(() {
      if (note == null) {
        _notes.insert(
          0,
          Note(
            id: 'note_${now.microsecondsSinceEpoch}_${_nextId++}',
            content: content,
            createdAt: now,
            updatedAt: now,
          ),
        );
        _searchController.clear();
        _searchQuery = '';
      } else {
        final index = _notes.indexWhere((item) => item.id == note.id);
        if (index != -1) {
          _notes[index] = note.copyWith(content: content, updatedAt: now);
        }
      }
    });
    await _saveWithFeedback();
  }

  Future<void> _delete(Note note) async {
    setState(() => _notes.removeWhere((item) => item.id == note.id));
    await _saveWithFeedback();
  }

  Future<void> _saveWithFeedback() async {
    try {
      await _persistNotes();
    } on Exception {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            content: const Text('Could not save notes. Please try again.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final canCreateNote = !_isLoading && _loadError == null;

    return ExercisePageScaffold(
      title: 'My Notes',
      floatingActionButton: canCreateNote
          ? FloatingActionButton.extended(
              key: const Key('notes_add_button'),
              onPressed: () => _showEditor(),
              elevation: 4,
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              shape: const StadiumBorder(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New note'),
            )
          : null,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const AppLoadingIndicator(label: 'Loading notes…');
    }
    if (_loadError != null) {
      return AppErrorState(
        title: 'Notes unavailable',
        message: _loadError!,
        onRetry: _loadNotes,
      );
    }

    final normalizedQuery = _searchQuery.trim().toLowerCase();
    final visibleNotes = normalizedQuery.isEmpty
        ? _notes
        : _notes
              .where(
                (note) => note.content.toLowerCase().contains(normalizedQuery),
              )
              .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth = math.min(constraints.maxWidth, 960.0);

        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: contentWidth,
            height: constraints.maxHeight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _NotesOverview(noteCount: _notes.length),
                if (_notes.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.medium),
                  _NotesSearchField(
                    controller: _searchController,
                    query: _searchQuery,
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                    onClear: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                  ),
                ],
                const SizedBox(height: AppSpacing.medium),
                Expanded(
                  child: _notes.isEmpty
                      ? const _NotesEmptyState()
                      : visibleNotes.isEmpty
                      ? _SearchEmptyState(query: _searchQuery)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _NotesSectionHeader(
                              resultCount: visibleNotes.length,
                              isSearching: normalizedQuery.isNotEmpty,
                            ),
                            const SizedBox(height: AppSpacing.small),
                            Expanded(
                              child: _NotesCollection(
                                notes: visibleNotes,
                                onEdit: (note) => _showEditor(note: note),
                                onDelete: _delete,
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NotesOverview extends StatelessWidget {
  const _NotesOverview({required this.noteCount});

  final int noteCount;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final countLabel = '$noteCount ${noteCount == 1 ? 'note' : 'notes'}';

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
            color: colors.primary.withValues(alpha: 0.2),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -42,
            top: -52,
            child: _OverviewBubble(
              size: 145,
              color: colors.onPrimary.withValues(alpha: 0.08),
            ),
          ),
          Positioned(
            left: -26,
            bottom: -60,
            child: _OverviewBubble(
              size: 120,
              color: colors.onPrimary.withValues(alpha: 0.06),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.large),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                          countLabel.toUpperCase(),
                          key: const Key('notes_count'),
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Ideas worth keeping',
                        style: textTheme.headlineSmall?.copyWith(
                          color: colors.onPrimary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xSmall),
                      Text(
                        noteCount == 0
                            ? 'Capture thoughts, plans, and inspiration in one place.'
                            : 'Everything important, organized and close at hand.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.onPrimary.withValues(alpha: 0.84),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.medium),
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: colors.onPrimary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(
                      color: colors.onPrimary.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Icon(
                    Icons.auto_stories_rounded,
                    color: colors.onPrimary,
                    size: 29,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewBubble extends StatelessWidget {
  const _OverviewBubble({required this.size, required this.color});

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

class _NotesSearchField extends StatelessWidget {
  const _NotesSearchField({
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return TextField(
      key: const Key('notes_search_input'),
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search your notes',
        prefixIcon: Icon(Icons.search_rounded, color: colors.primary),
        suffixIcon: query.isEmpty
            ? null
            : IconButton(
                key: const Key('notes_clear_search'),
                tooltip: 'Clear search',
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded),
              ),
        filled: true,
        fillColor: colors.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: colors.primary, width: 1.5),
        ),
      ),
    );
  }
}

class _NotesSectionHeader extends StatelessWidget {
  const _NotesSectionHeader({
    required this.resultCount,
    required this.isSearching,
  });

  final int resultCount;
  final bool isSearching;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Text(
          isSearching ? 'Search results' : 'Recent notes',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(width: AppSpacing.small),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: colors.secondaryContainer,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$resultCount',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: colors.onSecondaryContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _NotesCollection extends StatelessWidget {
  const _NotesCollection({
    required this.notes,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Note> notes;
  final ValueChanged<Note> onEdit;
  final ValueChanged<Note> onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accents = <Color>[
      colors.primary,
      const Color(0xFF00897B),
      const Color(0xFFEF8C00),
      colors.tertiary,
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 620) {
          return ListView.separated(
            padding: const EdgeInsets.only(top: 4, bottom: 96),
            itemCount: notes.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppSpacing.small),
            itemBuilder: (context, index) {
              final note = notes[index];
              return NoteCard(
                key: ValueKey(note.id),
                note: note,
                accentColor: accents[index % accents.length],
                onEdit: () => onEdit(note),
                onDelete: () => onDelete(note),
              );
            },
          );
        }

        final columnCount = constraints.maxWidth >= 880 ? 3 : 2;
        return GridView.builder(
          padding: const EdgeInsets.only(top: 4, bottom: 96),
          itemCount: notes.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columnCount,
            crossAxisSpacing: AppSpacing.medium,
            mainAxisSpacing: AppSpacing.medium,
            mainAxisExtent: 244,
          ),
          itemBuilder: (context, index) {
            final note = notes[index];
            return NoteCard(
              key: ValueKey(note.id),
              note: note,
              accentColor: accents[index % accents.length],
              onEdit: () => onEdit(note),
              onDelete: () => onDelete(note),
            );
          },
        );
      },
    );
  }
}

class _NotesEmptyState extends StatelessWidget {
  const _NotesEmptyState();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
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
                    colors: [colors.primaryContainer, colors.tertiaryContainer],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(
                  Icons.note_alt_rounded,
                  size: 38,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.medium),
              Text(
                'No notes yet',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.small),
              Text(
                'Use the New note button to capture your first idea.',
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
    );
  }
}

class _SearchEmptyState extends StatelessWidget {
  const _SearchEmptyState({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 34,
                color: colors.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: AppSpacing.medium),
            Text(
              'No matching notes',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.small),
            Text(
              'Nothing matched “${query.trim()}”. Try another keyword.',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
