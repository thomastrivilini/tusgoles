import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/match_entry.dart';
import '../services/match_repository.dart';
import '../utils/constants.dart';
import '../utils/stats_calculator.dart';
import '../widgets/stat_card.dart';
import 'match_form_screen.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key});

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
            appBar: AppBar(title: const Text('Inicio')),
            body: Center(
              child: Text('Error cargando partidos: ${snapshot.error}'),
            ),
          );
        }

        final matches = snapshot.data ?? [];
        final stats = StatsCalculator.summarize(matches);

        return Scaffold(
          appBar: AppBar(title: const Text('Inicio')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.pushNamed(context, MatchFormScreen.routeName);
            },
            icon: const Icon(Icons.add),
            label: const Text('Nuevo partido'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: matches.isEmpty
                ? _EmptyState(onCreate: () {
                    Navigator.pushNamed(context, MatchFormScreen.routeName);
                  })
                : ListView(
                    children: [
                      StatCard(
                        title: 'Partidos jugados',
                        value: stats.matchesPlayed.toString(),
                      ),
                      StatCard(
                        title: 'Goles totales',
                        value: stats.totalGoals.toString(),
                      ),
                      StatCard(
                        title: 'Asistencias totales',
                        value: stats.totalAssists.toString(),
                      ),
                      StatCard(
                        title: 'Promedio de goles',
                        value: stats.avgGoals.toStringAsFixed(1),
                      ),
                      StatCard(
                        title: 'Promedio de asistencias',
                        value: stats.avgAssists.toStringAsFixed(1),
                      ),
                      if (stats.bestMatch != null)
                        _BestMatchCard(match: stats.bestMatch!),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _BestMatchCard extends StatelessWidget {
  const _BestMatchCard({required this.match});

  final MatchEntry match;

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd/MM/yyyy');
    return StatCard(
      title: 'Mejor partido',
      value: '${match.myGoals} goles',
      subtitle: '${AppConstants.matchTypeLabel(match.type)} · '
          '${formatter.format(match.date)}',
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
            'Todavía no cargaste partidos.',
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
