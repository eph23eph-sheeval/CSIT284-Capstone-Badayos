class Book {
  final String id;
  final String title;
  final String author;
  final String genre;
  final String description;
  bool isBorrowed;
  DateTime? dueDate;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.genre,
    required this.description,
    this.isBorrowed = false,
    this.dueDate,
  });

  /// JSON map saved to Realtime Database (dates stored as milliseconds).
  Map<String, dynamic> toMap() => {
        'title': title,
        'author': author,
        'genre': genre,
        'description': description,
        'isBorrowed': isBorrowed,
        if (dueDate != null) 'dueDate': dueDate!.millisecondsSinceEpoch,
      };

  /// Builds a book from the JSON stored under books/{id}.
  factory Book.fromMap(String id, Map<String, dynamic> d) {
    final due = d['dueDate'];
    return Book(
      id: id,
      title: d['title'] as String? ?? '',
      author: d['author'] as String? ?? '',
      genre: d['genre'] as String? ?? '',
      description: d['description'] as String? ?? '',
      isBorrowed: d['isBorrowed'] as bool? ?? false,
      dueDate: due is num
          ? DateTime.fromMillisecondsSinceEpoch(due.toInt())
          : null,
    );
  }
}