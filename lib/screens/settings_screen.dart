import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/auth_service.dart';
import '../services/match_repository.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text('Política de privacidad'),
            subtitle: Text(AppConstants.privacyPolicyUrl),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => _openPrivacyPolicy(context),
          ),
          const Divider(),
          ListTile(
            title: const Text('Borrar todos mis datos'),
            subtitle: const Text('Elimina todos los partidos cargados.'),
            trailing: const Icon(Icons.delete_forever),
            onTap: () => _confirmDeleteAll(context),
          ),
          const Divider(),
          ListTile(
            title: const Text('Cerrar sesión'),
            subtitle: const Text('Se iniciará una sesión anónima nueva.'),
            trailing: const Icon(Icons.logout),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }

  Future<void> _openPrivacyPolicy(BuildContext context) async {
    final uri = Uri.parse(AppConstants.privacyPolicyUrl);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el enlace.')),
      );
    }
  }

  Future<void> _confirmDeleteAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Borrar todos mis datos'),
            content: const Text('Esta acción no se puede deshacer.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Borrar'),
              ),
            ],
          ),
        )) ??
        false;

    if (!confirmed || !context.mounted) return;
    final user = context.read<User?>();
    if (user == null) return;
    await context.read<MatchRepository>().deleteAllMatches(user.uid);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Datos eliminados.')),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    await context.read<AuthService>().signOutAndReauth();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sesión reiniciada.')),
    );
  }
}
