import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'library_store.dart';
import 'screens/book_list_screen.dart';
import 'screens/history_screen.dart';


const firebaseConfig = FirebaseOptions(
  apiKey: 'AIzaSyDHBbqaV14r75dOinjvvZymaEIbW3oQpHI',
  appId: '1:91014525324:web:553bd4ac4b61872482a6a9',
  messagingSenderId: '91014525324',
  projectId: 'book-tracker-badayos',
  authDomain: 'book-tracker-badayos.firebaseapp.com',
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
