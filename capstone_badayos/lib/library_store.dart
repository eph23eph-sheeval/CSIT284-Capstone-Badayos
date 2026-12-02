import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'models/book.dart';
import 'models/history_entry.dart';
import 'sample_data.dart';

/// Talks to Cloud Firestore. Screens listen to this and rebuild.
///
/// Structure:
///   books/{bookId}   -> title, author, genre, description, isBorrowed, dueDate
///   history/{docId}  -> bookId, bookTitle, author, borrowedAt, dueDate, returnedAt
class LibraryStore extends ChangeNotifier {
  static const int loanDays = 7;

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<Book> books = [];
  List<HistoryEntry> history = [];
  bool isLoading = true;
  String? error;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _booksSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _historySub;
  bool _seeding = false;

  LibraryStore() {
    _listen();
  }

  void _listen() {
    _booksSub = _db.collection('books').snapshots().listen(
      (snapshot) {
        if (snapshot.docs.isEmpty) {
          // First run: nothing in the database yet, so upload the book list.
          if (!snapshot.metadata.isFromCache) _seedBooks();
          return;
        }
        try {
          books = snapshot.docs
              .map((d) => Book.fromMap(d.id, d.data()))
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

    _historySub = _db.collection('history').snapshots().listen(
      (snapshot) {
        try {
          history = snapshot.docs
              .map((d) => HistoryEntry.fromMap(d.id, d.data()))
              .toList()
            ..sort((a, b) => b.borrowedAt.compareTo(a.borrowedAt));
        } catch (e) {
          error = 'Could not read history: $e';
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
      final batch = _db.batch();
      for (final b in sampleBooks()) {
        batch.set(_db.collection('books').doc('book_${b.id}'), b.toMap());
      }
      await batch.commit();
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

    final batch = _db.batch();
    batch.update(_db.collection('books').doc(book.id), {
      'isBorrowed': true,
      'dueDate': due.millisecondsSinceEpoch,
    });
    batch.set(_db.collection('history').doc(), {
      'bookId': book.id,
      'bookTitle': book.title,
      'author': book.author,
      'borrowedAt': now.millisecondsSinceEpoch,
      'dueDate': due.millisecondsSinceEpoch,
    });
    _commit(batch);
    return due;
  }

  void returnBook(Book book) {
    if (!book.isBorrowed) return;

    final batch = _db.batch();
    batch.update(_db.collection('books').doc(book.id), {
      'isBorrowed': false,
      'dueDate': FieldValue.delete(), // removes the field
    });
    // Close the open history entry for this book.
    for (final entry in history) {
      if (entry.bookId == book.id && !entry.isReturned) {
        batch.update(_db.collection('history').doc(entry.id), {
          'returnedAt': DateTime.now().millisecondsSinceEpoch,
        });
        break;
      }
    }
    _commit(batch);
  }

  // Not awaited on purpose: the UI updates instantly, then syncs to the server.
  void _commit(WriteBatch batch) {
    batch.commit().catchError((Object e) {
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