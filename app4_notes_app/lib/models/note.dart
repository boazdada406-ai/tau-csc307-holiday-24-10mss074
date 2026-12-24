class Note {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final bool isDone;
  final bool isPinned;

  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    this.isDone = false,
    this.isPinned = false,
  });

  Note copyWith({
    String? title,
    String? body,
    DateTime? timestamp,
    bool? isDone,
    bool? isPinned,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      timestamp: timestamp ?? this.timestamp,
      isDone: isDone ?? this.isDone,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'timestamp': timestamp.toIso8601String(),
        'isDone': isDone,
        'isPinned': isPinned,
      };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        isDone: json['isDone'] as bool? ?? false,
        isPinned: json['isPinned'] as bool? ?? false,
      );
}
