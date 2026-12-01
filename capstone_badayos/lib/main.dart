import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'library_store.dart';
import 'screens/book_list_screen.dart';
import 'screens/history_screen.dart';


const firebaseConfig = FirebaseOptions(
  apiKey: 'AIzaSyCo6r6LXpl-FLKLXAtnsHt4ZqwHXopiO70',
  appId: '1:945368418892:web:0945b2fbb2c2b75dd5c2e9',
  messagingSenderId: '945368418892',
  projectId: 'book-borrowing-tracker-badayos',
  authDomain: 'book-borrowing-tracker-badayos.firebaseapp.com',
  databaseURL:
      'https://book-borrowing-tracker-badayos-default-rtdb.asia-southeast1.firebasedatabase.app',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseConfig);
  runApp(const BookTrackerApp());
}

class BookTrackerApp extends StatelessWidget {
  const BookTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Book Borrowing Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final LibraryStore _store = LibraryStore();
  int _index = 0;

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_index == 0 ? 'Library' : 'My History')),
      body: IndexedStack(
        index: _index,
        children: [
          BookListScreen(store: _store),
          HistoryScreen(store: _store),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }
}