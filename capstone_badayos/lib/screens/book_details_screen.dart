import 'package:flutter/material.dart';

import '../library_store.dart';
import '../utils.dart';
import '../widgets/book_card.dart';

class BookDetailsScreen extends StatelessWidget {
  final String bookId;
  final LibraryStore store;

  const BookDetailsScreen({super.key, required this.bookId, required this.store});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Book Details')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          // Look the book up again each time so we always show fresh data.
          final book = store.byId(bookId);
          if (book == null) {
            return const Center(child: Text('Book not found.'));
          }
          final due = book.dueDate;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Icon(Icons.menu_book, size: 80, color: scheme.primary),
              const SizedBox(height: 16),
              Text(book.title,
                  textAlign: TextAlign.center, style: textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text('by ${book.author}',
                  textAlign: TextAlign.center, style: textTheme.titleMedium),
              const SizedBox(height: 12),
              Center(child: Chip(label: Text(book.genre))),
              const SizedBox(height: 16),
              Text(book.description, style: textTheme.bodyLarge),
              const SizedBox(height: 24),
              ListTile(
                leading: Icon(
                  book.isBorrowed ? Icons.bookmark : Icons.check_circle_outline,
                  color: book.isBorrowed ? scheme.error : Colors.green[700],
                ),
                title: Text(book.isBorrowed ? 'Currently borrowed' : 'Available'),
                subtitle: (book.isBorrowed && due != null)
                    ? Text('Due: ${formatDate(due)} (${dueStatus(due)})')
                    : null,
              ),
              const SizedBox(height: 16),
              Center(child: BorrowReturnButton(book: book, store: store)),
            ],
          );
        },
      ),
    );
  }
}