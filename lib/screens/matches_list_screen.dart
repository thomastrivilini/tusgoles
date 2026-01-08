import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/match_entry.dart';
import '../services/match_repository.dart';
import '../utils/constants.dart';
import 'match_detail_screen.dart';
import 'match_form_screen.dart';

class MatchesListScreen extends StatefulWidget {
  const MatchesListScreen({super.key});

  @override
  State<MatchesListScreen> createState() => _MatchesListScreenState();
}

class _MatchesListScreenState extends State<MatchesListScreen> {
  String _selectedType = 'Todos';

  @override
  Widget build(BuildContext context) {
    final user = context.watch<User?>();
    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return StreamBuilder<List<MatchEntry>>(
      stream: context.read<MatchRepository>().watchMatches(user.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Partidos')),
            body: Center(
              child: Text('Error cargando partidos: ${snapshot.error}'),
            ),
          );
        }

        final matches = snapshot.data ?? [];
        final filteredMatches = _selectedType == 'Todos'
            ? matches
            : matches.where((m) => m.type == _selectedType).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Partidos'),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: DropdownButton<String>(
                  value: _selectedType,
                  underline: const SizedBox.shrink(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _selectedType = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem(
                      value: 'Todos',
                      child: Text('Todos'),
                    ),
                    ...AppConstants.matchTypes.map(
                      (type) => DropdownMenuItem(
                        value: type,
                        child: Text(AppConstants.matchTypeLabel(type)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.pushNamed(context, MatchFormScreen.routeName);
            },
            icon: const Icon(Icons.add),
            label: const Text('Nuevo'),
          ),
          body: filteredMatches.isEmpty
              ? _EmptyState(onCreate: () {
                  Navigator.pushNamed(context, MatchFormScreen.routeName);
                })
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredMatches.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final match = filteredMatches[index];
                    return _MatchTile(match: match);
                  },
                ),
        );
      },
    );
  }
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({required this.match});

  final MatchEntry match;

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd/MM/yyyy');
    return Card(
      child: ListTile(
        title: Text('${match.teamA} vs ${match.teamB}'),
        subtitle: Text(
          '${formatter.format(match.date)} · ${AppConstants.matchTypeLabel(match.type)}',
        ),
        trailing: Text('${match.goalsA}-${match.goalsB}'),
        onTap: () {
          Navigator.pushNamed(
            context,
            MatchDetailScreen.routeName,
            arguments: match,
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.sports_soccer, size: 64),
          const SizedBox(height: 16),
          const Text(
            'No hay partidos para mostrar.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onCreate,
            child: const Text('Cargar primer partido'),
          ),
        ],
      ),
    );
  }
}
