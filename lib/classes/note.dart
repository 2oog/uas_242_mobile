/// A model class representing a single note.
class Note {
  /// The unique identifier for the note, now a String provided by the user.
  String id;

  /// The title of the note. Can be empty.
  String title;

  /// The main content of the note. Can be empty.
  String content;

  /// The city associated with the note.
  String category;

  /// Constructs a [Note] instance.
  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
  });

  /// Converts a [Note] object into a [Map] object.
  Map<String, dynamic> toMap() {
    return {'id': id, 'title': title, 'content': content, 'category': category};
  }

  /// A factory constructor that creates a [Note] object from a [Map] object.
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      category: map['category'] ?? 'N/A',
    );
  }

  /// An override of the `toString` method for easier debugging.
  @override
  String toString() {
    return 'Note{id: $id, title: $title, content: $content, category: $category}';
  }
}
