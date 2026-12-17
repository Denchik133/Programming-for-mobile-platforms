import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'repositories/notes_repository.dart';
import 'repositories/users_repository.dart';
import 'screens/notes_screen.dart';
import 'screens/search_history_screen.dart';
import 'screens/users_screen.dart';
import 'services/search_history_service.dart';
import 'services/user_cache.dart';

void main() {
  runApp(const ModuleControlApp());
}

class ModuleControlApp extends StatelessWidget {
  const ModuleControlApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Advanced',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF245B84)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        cardTheme: const CardThemeData(
          elevation: 0,
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        ),
      ),
      home: const ModuleHomeScreen(),
    );
  }
}

class ModuleHomeScreen extends StatefulWidget {
  const ModuleHomeScreen({super.key});

  @override
  State<ModuleHomeScreen> createState() => _ModuleHomeScreenState();
}

class _ModuleHomeScreenState extends State<ModuleHomeScreen> {
  int _selectedIndex = 0;

  late final http.Client _httpClient = http.Client();
  late final List<Widget> _screens = [
    SearchHistoryScreen(service: SearchHistoryService()),
    NotesScreen(repository: NotesRepository()),
    UsersScreen(
      repository: UsersRepository(
        client: _httpClient,
        cache: PreferencesUserCache(),
      ),
    ),
  ];

  @override
  void dispose() {
    _httpClient.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.manage_search_outlined),
            selectedIcon: Icon(Icons.manage_search),
            label: 'Пошук',
          ),
          NavigationDestination(
            icon: Icon(Icons.note_alt_outlined),
            selectedIcon: Icon(Icons.note_alt),
            label: 'Нотатки',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Користувачі',
          ),
        ],
      ),
    );
  }
}
