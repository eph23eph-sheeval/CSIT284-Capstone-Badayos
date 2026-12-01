import 'package:flutter/material.dart';

import '../library_store.dart';
import '../widgets/history_card.dart';

class HistoryScreen extends StatelessWidget {
  final LibraryStore store;

  const HistoryScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (store.history.isEmpty) {
          return const Center(
            child: Text(
              'No borrowing history yet.\nBorrow a book from the Library tab.',
              textAlign: TextAlign.center,
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: store.history.length,
          itemBuilder: (context, i) => HistoryCard(entry: store.history[i]),
        );
      },
    );
  }
}