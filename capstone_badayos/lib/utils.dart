const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// Example: Dec 8, 2026
String formatDate(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

/// Days from today until [due]. Negative means overdue.
int daysLeft(DateTime due) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final dueDay = DateTime(due.year, due.month, due.day);
  return dueDay.difference(today).inDays;
}

bool isOverdue(DateTime due) => daysLeft(due) < 0;

/// Example: "3 days left", "Due today", "Overdue by 2 days"
String dueStatus(DateTime due) {
  final left = daysLeft(due);
  if (left < 0) {
    final d = -left;
    return 'Overdue by $d day${d == 1 ? '' : 's'}';
  }
  if (left == 0) return 'Due today';
  return '$left day${left == 1 ? '' : 's'} left';
}