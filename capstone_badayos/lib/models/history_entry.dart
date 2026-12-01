DateTime? _toDate(dynamic value) =>
    value is num ? DateTime.fromMillisecondsSinceEpoch(value.toInt()) : null;

class HistoryEntry {
  final String id;
  final String bookId;
  final String bookTitle;
  final String author;
  final DateTime borrowedAt;
  final DateTime dueDate;
  final DateTime? returnedAt;

  HistoryEntry({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.author,
    required this.borrowedAt,
    required this.dueDate,
    this.returnedAt,
  });

  bool get isReturned => returnedAt != null;

  /// Builds an entry from the JSON stored under history/{id}.
  factory HistoryEntry.fromMap(String id, Map<String, dynamic> d) {
    return HistoryEntry(
      id: id,
      bookId: d['bookId'] as String? ?? '',
      bookTitle: d['bookTitle'] as String? ?? '',
      author: d['author'] as String? ?? '',
      borrowedAt: _toDate(d['borrowedAt']) ?? DateTime.now(),
      dueDate: _toDate(d['dueDate']) ?? DateTime.now(),
      returnedAt: _toDate(d['returnedAt']),
    );
  }
}