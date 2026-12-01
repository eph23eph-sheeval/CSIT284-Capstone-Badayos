import 'package:flutter/material.dart';

import '../library_store.dart';
import '../models/book.dart';
import '../utils.dart';

/// Borrow / Return button used on the card and the details screen.
class BorrowReturnButton extends StatelessWidget {
  final Book book;
  final LibraryStore store;

  const BorrowReturnButton({super.key, required this.book, required this.store});

  @override
  Widget build(BuildContext context) {
    if (book.isBorrowed) {
      return OutlinedButton(
        onPressed: () {
          store.returnBook(book);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Returned "${book.title}"')),
          );
        },
        child: const Text('Return'),
      );
    }
    return FilledButton(
      onPressed: () {
        final due = store.borrow(book);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Borrowed "${book.title}". Due ${formatDate(due)}'),
          ),
        );
      },
      child: const Text('Borrow'),
    );
  }
}

class BookCard extends StatelessWidget {
  final Book book;
  final LibraryStore store;
  final VoidCallback onTap;

  const BookCard({
    super.key,
    required this.book,
    required this.store,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final due = book.dueDate;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: book.isBorrowed
                    ? scheme.secondaryContainer
                    : scheme.primaryContainer,
                child: Icon(book.isBorrowed ? Icons.bookmark : Icons.menu_book),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title,
                        style: Theme.of(context).textTheme.titleMedium),
                    Text(book.author),
                    const SizedBox(height: 2),
                    Text(
                      book.isBorrowed ? 'Borrowed' : 'Available',
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            book.isBorrowed ? scheme.error : Colors.green[700],
                      ),
                    ),
                    if (book.isBorrowed && due != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Due: ${formatDate(due)} (${dueStatus(due)})',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isOverdue(due)
                                ? scheme.error
                                : scheme.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              BorrowReturnButton(book: book, store: store),
            ],
          ),
        ),
      ),
    );
  }
}