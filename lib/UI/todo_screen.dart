import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';
import '../models/models.dart';

class TodoScreen extends ConsumerWidget {
  const TodoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(noteStreamProvider);
    final selectedNotes = ref.watch(selectedNotesProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final isSelectionMode = selectedNotes.isNotEmpty;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(
          isSelectionMode ? '${selectedNotes.length} selected' : 'My Notes',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        backgroundColor: isSelectionMode ? colorScheme.primaryContainer : Colors.transparent,
        surfaceTintColor: Colors.transparent,
        leading: isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => ref.read(selectedNotesProvider.notifier).state = {},
              )
            : null,
        actions: [
          if (isSelectionMode)
            IconButton(
              onPressed: () async {
                final database = ref.read(databaseProvider);
                await database.deleteMultipleNotes(selectedNotes.toList());
                ref.read(selectedNotesProvider.notifier).state = {};
              },
              icon: Icon(Icons.delete_outline_rounded, color: colorScheme.error),
            )
          else
            Container(
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                onPressed: () => ref.read(databaseProvider).signOut(),
                icon: Icon(Icons.logout_rounded, color: colorScheme.onPrimaryContainer),
              ),
            ),
        ],
      ),
      body: notesAsync.when(
        data: (notes) {
          if (notes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.note_alt_outlined, size: 100, color: colorScheme.primary.withOpacity(0.2)),
                  const SizedBox(height: 16),
                  Text(
                    'No notes yet',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Tap the + button to add your first note'),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: notes.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final note = notes[index];
              final isSelected = selectedNotes.contains(note.id);
              return _NoteCard(
                note: note,
                isSelected: isSelected,
                isSelectionMode: isSelectionMode,
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline_rounded, size: 60, color: Colors.redAccent),
                const SizedBox(height: 16),
                Text(
                  'Database Error',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Make sure the "notes" table exists in your Supabase dashboard.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: isSelectionMode
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showAddNoteDialog(context, ref),
              label: const Text('New Note'),
              icon: const Icon(Icons.add),
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
            ),
    );
  }

  void _showAddNoteDialog(BuildContext context, WidgetRef ref) {
    final textController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Quick Note',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: textController,
              autofocus: true,
              maxLines: null,
              decoration: const InputDecoration(
                hintText: 'What\'s on your mind?',
                fillColor: Colors.transparent,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                if (textController.text.isNotEmpty) {
                  ref.read(databaseProvider).createNote(textController.text);
                  Navigator.pop(context);
                }
              },
              child: const Text('Save Note'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _NoteCard extends ConsumerWidget {
  final Note note;
  final bool isSelected;
  final bool isSelectionMode;

  const _NoteCard({
    required this.note,
    required this.isSelected,
    required this.isSelectionMode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;

    return Dismissible(
      key: Key(note.id),
      direction: isSelectionMode ? DismissDirection.none : DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) => ref.read(databaseProvider).deleteNote(note.id),
      child: InkWell(
        onTap: () {
          if (isSelectionMode) {
            _toggleSelection(ref);
          } else {
            ref.read(databaseProvider).updateNote(note);
          }
        },
        onLongPress: () => _toggleSelection(ref),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected
                ? colorScheme.primary.withOpacity(0.1)
                : (note.isComplete ? colorScheme.surfaceVariant.withOpacity(0.5) : colorScheme.surface),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? colorScheme.primary
                  : (note.isComplete ? Colors.transparent : colorScheme.outlineVariant),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: isSelected
                    ? Icon(Icons.check_circle_rounded, color: colorScheme.primary, key: const ValueKey('selected'))
                    : AnimatedContainer(
                        key: const ValueKey('not_selected'),
                        duration: const Duration(milliseconds: 200),
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: note.isComplete ? Colors.green : Colors.transparent,
                          border: Border.all(
                            color: note.isComplete ? Colors.green : colorScheme.primary,
                            width: 2,
                          ),
                        ),
                        child: note.isComplete
                            ? const Icon(Icons.check, size: 18, color: Colors.white)
                            : null,
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  note.content,
                  style: TextStyle(
                    fontSize: 16,
                    decoration: note.isComplete ? TextDecoration.lineThrough : null,
                    color: note.isComplete ? colorScheme.onSurfaceVariant : colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggleSelection(WidgetRef ref) {
    final currentSelected = ref.read(selectedNotesProvider);
    final newSelected = Set<String>.from(currentSelected);
    if (newSelected.contains(note.id)) {
      newSelected.remove(note.id);
    } else {
      newSelected.add(note.id);
    }
    ref.read(selectedNotesProvider.notifier).state = newSelected;
  }
}
