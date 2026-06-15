class Note {
  final String id;
  final String content;
  final bool isComplete;
  final String userId;

  Note({
    required this.id,
    required this.content,
    required this.isComplete,
    required this.userId,
  });

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] as String,
      content: map['content'] as String,
      isComplete: map['is_complete'] as bool? ?? false,
      userId: map['user_id'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'content': content,
      'is_complete': isComplete,
      'user_id': userId,
    };
  }
}
