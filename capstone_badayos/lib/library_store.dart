import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

import 'models/book.dart';
import 'models/history_entry.dart';
import 'sample_data.dart';

Map<String, dynamic> _asMap(Object? value) =>
    Map<String, dynamic>.from(value as Map);

/// Talks to Firebase Realtime Database. Screens listen to this and rebuild.
///
/// JSON structure:
///   books/{bookId}   -> title, author, genre, description, isBorrowed, dueDate
///   history/{pushId} -> bookId, bookTitle, author, borrowedAt, dueDate, returnedAt
class LibraryStore extends ChangeNotifier {
  static const int loanDays = 7;

  /// Leave empty normally. Only if you get a "databaseURL" error, paste your
  /// database URL from the Firebase console here (the link shown at the top of
  /// the Realtime Database page, e.g. https://xxxx-default-rtdb.asia-southeast1.firebasedatabase.app).
  static const String _databaseUrl = '';

  final FirebaseDatabase _db = _databaseUrl.isEmpty
      ? FirebaseDatabase.instance
      : FirebaseDatabase.instanceFor(
          app: Firebase.app(),
          databaseURL: _databaseUrl,
        );

  List<Book> books = [];
  List<HistoryEntry> history = [];
  bool isLoading = true;
  String? error;

  StreamSubscription<DatabaseEvent>? _booksSub;
  StreamSubscription<DatabaseEvent>? _historySub;
  bool _seeding = false;

  LibraryStore() {
    _listen();
  }

  void _listen() {
    _booksSub = _db.ref('books').onValue.listen(
      (event) {
        final value = event.snapshot.value;
        if (value == null) {
          // First run: nothing in the database yet, so upload the book list.
          _seedBooks();
          return;
        }
        try {
          final map = value as Map;
          books = map.entries
              .map((e) => Book.fromMap(e.key.toString(), _asMap(e.value)))
              .toList()
            ..sort((a, b) => _numberOf(a).compareTo(_numberOf(b)));
          error = null;
        } catch (e) {
          error = 'Could not read books: $e';
        }
        isLoading = false;
        notifyListeners();
      },
      onError: (Object e) {
        error = e.toString();
        isLoading = false;
        notifyListeners();
      },
    );

    _historySub = _db.ref('history').onValue.listen(
      (event) {
        final value = event.snapshot.value;
        if (value == null) {
          history = [];
        } else {
          try {
            final map = value as Map;
            history = map.entries
                .map((e) =>
                    HistoryEntry.fromMap(e.key.toString(), _asMap(e.value)))
                .toList()
              ..sort((a, b) => b.borrowedAt.compareTo(a.borrowedAt));
          } catch (e) {
            error = 'Could not read history: $e';
          }
        }
        notifyListeners();
      },
      onError: (Object e) {
        error = e.toString();
        notifyListeners();
      },
    );
  }

  int _numberOf(Book b) =>
      int.tryParse(b.id.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  /// Uploads the hardcoded book list once (when the database is empty).
  Future<void> _seedBooks() async {
    if (_seeding) return;
    _seeding = true;
    try {
      final data = {
        for (final b in sampleBooks()) 'book_${b.id}': b.toMap(),
      };
      await _db.ref('books').set(data);
    } catch (e) {
      error = e.toString();
      isLoading = false;
      notifyListeners();
    } finally {
      _seeding = false;
    }
  }

  Book? byId(String id) {
    for (final b in books) {
      if (b.id == id) return b;
    }
    return null;
  }

  /// Search by title, author, or genre.
  List<Book> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return books;
    return books
        .where((b) =>
            b.title.toLowerCase().contains(q) ||
            b.author.toLowerCase().contains(q) ||
            b.genre.toLowerCase().contains(q))
        .toList();
  }

  /// Borrows a book and returns its due date.
  DateTime borrow(Book book) {
    final now = DateTime.now();
    final due = now.add(const Duration(days: loanDays));
    if (book.isBorrowed) return book.dueDate ?? due;

    final historyKey = _db.ref('history').push().key!;
    _save({
      'books/${book.id}/isBorrowed': true,
      'books/${book.id}/dueDate': due.millisecondsSinceEpoch,
      'history/$historyKey': {
        'bookId': book.id,
        'bookTitle': book.title,
        'author': book.author,
        'borrowedAt': now.millisecondsSinceEpoch,
        'dueDate': due.millisecondsSinceEpoch,
      },
    });
    return due;
  }

  void returnBook(Book book) {
    if (!book.isBorrowed) return;

    final updates = <String, Object?>{
      'books/${book.id}/isBorrowed': false,
      'books/${book.id}/dueDate': null, // null deletes the field
    };
    // Close the open history entry for this book.
    for (final entry in history) {
      if (entry.bookId == book.id && !entry.isReturned) {
        updates['history/${entry.id}/returnedAt'] =
            DateTime.now().millisecondsSinceEpoch;
        break;
      }
    }
    _save(updates);
  }

  // Not awaited on purpose: the UI updates instantly, then syncs to the server.
  void _save(Map<String, Object?> updates) {
    _db.ref().update(updates).catchError((Object e) {
      error = e.toString();
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _booksSub?.cancel();
    _historySub?.cancel();
    super.dispose();
  }
}