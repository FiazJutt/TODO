import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

class NoteDatabase {
  final _client = Supabase.instance.client;
  final _table = Supabase.instance.client.from('notes');

  // Create
  Future createNote(String content) async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    
    await _table.insert({
      'content': content,
      'user_id': user.id,
    });
  }

  // Read (Stream)
  Stream<List<Note>> getNoteStream() {
    final user = _client.auth.currentUser;
    if (user == null) return const Stream.empty();

    return _client
        .from('notes')
        .stream(primaryKey: ['id'])
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .map((data) => data.map((map) => Note.fromMap(map)).toList());
  }

  // Update
  Future updateNote(Note note) async {
    await _table
        .update({'is_complete': !note.isComplete})
        .eq('id', note.id);
  }

  // Delete
  Future deleteNote(String id) async {
    await _table.delete().eq('id', id);
  }

  // Bulk Delete
  Future deleteMultipleNotes(List<String> ids) async {
    await _table.delete().inFilter('id', ids);
  }

  // Auth helper
  Future signOut() => _client.auth.signOut();
}
