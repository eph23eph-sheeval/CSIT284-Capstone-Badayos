import 'package:flutter/material.dart';

import '../models/history_entry.dart';
import '../utils.dart';

class HistoryCard extends StatelessWidget {
  final HistoryEntry entry;

  const HistoryCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final returned = entry.isReturned;
    return Card(
      child: ListTile(
        leading: Icon(
          returned ? Icons.check_circle : Icons.timelapse,
          color: returned ? Colors.green : Colors.orange,
        ),
        title: Text(entry.bookTitle),
        isThreeLine: true,
        subtitle: Text(
          '${entry.author}\n'
          'Borrowed: ${formatDate(entry.borrowedAt)}   Due: ${formatDate(entry.dueDate)}\n'
          '${returned ? 'Returned: ${formatDate(entry.returnedAt!)}' : 'Not yet returned'}',
        ),
      ),
    );
  }
}