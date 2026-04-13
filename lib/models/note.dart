class Note {
  final int? id;
  final String title;
  final String description;
  final int position;

  Note({
    this.id,
    required this.title,
    required this.description,
    required this.position,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'position': position,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      position: map['position'],
    );
  }

  Note copyWith({int? id, String? title, String? description, int? position}) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      position: position ?? this.position,
    );
  }
}
