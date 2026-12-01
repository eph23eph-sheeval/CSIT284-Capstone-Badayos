import 'package:flutter/material.dart';

import '../library_store.dart';
import '../widgets/book_card.dart';
import 'book_details_screen.dart';

class BookListScreen extends StatefulWidget {
  final LibraryStore store;

  const BookListScreen({super.key, required this.store});

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        if (widget.store.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (widget.store.error != null && widget.store.books.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Could not load books.\n${widget.store.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final results = widget.store.search(_query);

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Search by title, author, or genre',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? const Center(child: Text('No books found.'))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      itemCount: results.length,
                      itemBuilder: (context, i) {
                        final book = results[i];
                        return BookCard(
                          book: book,
                          store: widget.store,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BookDetailsScreen(
                                bookId: book.id,
                                store: widget.store,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}