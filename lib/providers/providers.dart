import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database.dart';
import '../models/models.dart';

final databaseProvider = Provider((ref) => NoteDatabase());

final noteStreamProvider = StreamProvider<List<Note>>((ref) {
  return ref.watch(databaseProvider).getNoteStream();
});

final selectedNotesProvider = StateProvider<Set<String>>((ref) => {});
