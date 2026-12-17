class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory Note.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final body = json['body'];
    final updatedAt = json['updatedAt'];
    if (id is! String ||
        title is! String ||
        body is! String ||
        updatedAt is! String) {
      throw const FormatException('Нотатка має некоректний формат.');
    }
    return Note(
      id: id,
      title: title,
      body: body,
      updatedAt: DateTime.parse(updatedAt),
    );
  }
}
