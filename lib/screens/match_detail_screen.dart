import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/match_entry.dart';
import '../services/match_repository.dart';
import '../utils/constants.dart';
import 'match_form_screen.dart';

class MatchDetailScreen extends StatelessWidget {
  const MatchDetailScreen({super.key});

  static const String routeName = '/match-detail';

  @override
  Widget build(BuildContext context) {
    final match = ModalRoute.of(context)?.settings.arguments as MatchEntry?;
    if (match == null) {
      return const Scaffold(
        body: Center(child: Text('No se encontró el partido.')),
      );
    }

    final formatter = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del partido'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(
                context,
                MatchFormScreen.routeName,
                arguments: match,
              );
            },
            icon: const Icon(Icons.edit),
          ),
          IconButton(
            onPressed: () async {
              final confirm = await _confirmDelete(context);
              if (!context.mounted || !confirm) return;
              await context.read<MatchRepository>().deleteMatch(match.id);
              if (!context.mounted) return;
              Navigator.pop(context);
            },
            icon: const Icon(Icons.delete),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _InfoRow(label: 'Fecha', value: formatter.format(match.date)),
          _InfoRow(
            label: 'Tipo de partido',
            value: AppConstants.matchTypeLabel(match.type),
          ),
          _InfoRow(label: 'Equipo A', value: match.teamA),
          _InfoRow(label: 'Equipo B', value: match.teamB),
          _InfoRow(
            label: 'Resultado',
            value: '${match.goalsA} - ${match.goalsB}',
          ),
          _InfoRow(label: 'Mis goles', value: match.myGoals.toString()),
          _InfoRow(
            label: 'Mis asistencias',
            value: match.myAssists.toString(),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    return (await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Eliminar partido'),
            content: const Text('¿Seguro que querés eliminar este partido?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Eliminar'),
              ),
            ],
          ),
        )) ??
        false;
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
