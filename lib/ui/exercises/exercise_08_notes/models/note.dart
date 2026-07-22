import 'dart:convert';

class Note {
  const Note({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;

  Note copyWith({String? content, DateTime? updatedAt}) {
    return Note(
      id: id,
      content: content ?? this.content,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'content': content,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory Note.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final content = json['content'];
    final createdAt = DateTime.tryParse(json['createdAt']?.toString() ?? '');
    final updatedAt = DateTime.tryParse(json['updatedAt']?.toString() ?? '');
    if (id is! String ||
        content is! String ||
        createdAt == null ||
        updatedAt == null) {
      throw const FormatException('Invalid note data.');
    }
    return Note(
      id: id,
      content: content,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static String encodeList(Iterable<Note> notes) {
    return jsonEncode(notes.map((note) => note.toJson()).toList());
  }

  static List<Note> decodeList(String source) {
    try {
      final decoded = jsonDecode(source);
      if (decoded is! List<dynamic>) {
        return [];
      }
      final notes = <Note>[];
      for (final item in decoded) {
        if (item is! Map<String, dynamic>) {
          continue;
        }
        try {
          notes.add(Note.fromJson(item));
        } on FormatException {
          continue;
        }
      }
      return notes;
    } on FormatException {
      return [];
    }
  }
}
