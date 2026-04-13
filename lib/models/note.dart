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

  // Convert a Note into a Map for the database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'position': position,
    };
  }

  // Create a Note from a database Map
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      position: map['position'],
    );
  }

  // Helper method to copy a note with changes (useful for updates)
  Note copyWith({int? id, String? title, String? description, int? position}) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      position: position ?? this.position,
    );
  }
}