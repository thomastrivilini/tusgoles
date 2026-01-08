import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/home_dashboard_screen.dart';
import 'screens/match_detail_screen.dart';
import 'screens/match_form_screen.dart';
import 'screens/matches_list_screen.dart';
import 'screens/settings_screen.dart';
import 'services/auth_service.dart';
import 'services/match_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FutStatsApp());
}

class FutStatsApp extends StatelessWidget {
  const FutStatsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<MatchRepository>(create: (_) => MatchRepository()),
        StreamProvider<User?>(
          create: (context) => context.read<AuthService>().authStateChanges(),
          initialData: null,
        ),
      ],
      child: MaterialApp(
        title: 'FutStats',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
          useMaterial3: true,
        ),
        home: const BootstrapScreen(),
        routes: {
          MatchFormScreen.routeName: (_) => const MatchFormScreen(),
          MatchDetailScreen.routeName: (_) => const MatchDetailScreen(),
        },
      ),
    );
  }
}

class BootstrapScreen extends StatelessWidget {
  const BootstrapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initialize(context),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text(
                'Error al iniciar la app: ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return const MainShell();
      },
    );
  }

  Future<void> _initialize(BuildContext context) async {
    await Firebase.initializeApp();
    await context.read<AuthService>().ensureSignedIn();
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final List<Widget> _screens = const [
    HomeDashboardScreen(),
    MatchesListScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) {
          setState(() {
            _index = value;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt),
            label: 'Partidos',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}
