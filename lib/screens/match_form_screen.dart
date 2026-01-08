import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/match_entry.dart';
import '../services/match_repository.dart';
import '../utils/constants.dart';

class MatchFormScreen extends StatefulWidget {
  const MatchFormScreen({super.key});

  static const String routeName = '/match-form';

  @override
  State<MatchFormScreen> createState() => _MatchFormScreenState();
}

class _MatchFormScreenState extends State<MatchFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _teamAController = TextEditingController();
  final _teamBController = TextEditingController();
  final _goalsAController = TextEditingController(text: '0');
  final _goalsBController = TextEditingController(text: '0');
  final _myGoalsController = TextEditingController(text: '0');
  final _myAssistsController = TextEditingController(text: '0');

  DateTime _selectedDate = DateTime.now();
  String _selectedType = AppConstants.matchTypes.first;
  MatchEntry? _editingMatch;

  @override
  void dispose() {
    _teamAController.dispose();
    _teamBController.dispose();
    _goalsAController.dispose();
    _goalsBController.dispose();
    _myGoalsController.dispose();
    _myAssistsController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final match = ModalRoute.of(context)?.settings.arguments as MatchEntry?;
    if (match != null && _editingMatch == null) {
      _editingMatch = match;
      _selectedDate = match.date;
      _selectedType = match.type;
      _teamAController.text = match.teamA;
      _teamBController.text = match.teamB;
      _goalsAController.text = match.goalsA.toString();
      _goalsBController.text = match.goalsB.toString();
      _myGoalsController.text = match.myGoals.toString();
      _myAssistsController.text = match.myAssists.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text(_editingMatch == null
            ? 'Nuevo partido'
            : 'Editar partido'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildTypeField(),
            const SizedBox(height: 12),
            _buildDateField(formatter),
            const SizedBox(height: 12),
            TextFormField(
              controller: _teamAController,
              decoration: const InputDecoration(
                labelText: 'Equipo A',
                border: OutlineInputBorder(),
              ),
              validator: _requiredValidator,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _teamBController,
              decoration: const InputDecoration(
                labelText: 'Equipo B',
                border: OutlineInputBorder(),
              ),
              validator: _requiredValidator,
            ),
            const SizedBox(height: 12),
            _buildScoreFields(),
            const SizedBox(height: 12),
            _buildPersonalFields(),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submit,
              child: Text(_editingMatch == null ? 'Guardar partido' : 'Guardar cambios'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeField() {
    return DropdownButtonFormField<String>(
      value: _selectedType,
      decoration: const InputDecoration(
        labelText: 'Tipo de partido',
        border: OutlineInputBorder(),
      ),
      items: AppConstants.matchTypes
          .map((type) => DropdownMenuItem(
                value: type,
                child: Text(AppConstants.matchTypeLabel(type)),
              ))
          .toList(),
      onChanged: (value) {
        if (value == null) return;
        setState(() {
          _selectedType = value;
        });
      },
    );
  }

  Widget _buildDateField(DateFormat formatter) {
    return InkWell(
      onTap: _pickDate,
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Fecha',
          border: OutlineInputBorder(),
        ),
        child: Text(formatter.format(_selectedDate)),
      ),
    );
  }

  Widget _buildScoreFields() {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _goalsAController,
            decoration: const InputDecoration(
              labelText: 'Goles A',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            validator: _intValidator,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: _goalsBController,
            decoration: const InputDecoration(
              labelText: 'Goles B',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            validator: _intValidator,
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalFields() {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _myGoalsController,
            decoration: const InputDecoration(
              labelText: 'Mis goles',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            validator: _intValidator,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: _myAssistsController,
            decoration: const InputDecoration(
              labelText: 'Mis asistencias',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            validator: _intValidator,
          ),
        ),
      ],
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Campo obligatorio';
    }
    return null;
  }

  String? _intValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Campo obligatorio';
    }
    final parsed = int.tryParse(value);
    if (parsed == null || parsed < 0 || parsed > 99) {
      return 'Ingresá un número entre 0 y 99';
    }
    return null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final user = context.read<User?>();
    if (user == null) return;

    final entry = MatchEntry(
      id: _editingMatch?.id ?? '',
      userId: user.uid,
      createdAt: _editingMatch?.createdAt ?? DateTime.now(),
      date: _selectedDate,
      type: _selectedType,
      teamA: _teamAController.text.trim(),
      teamB: _teamBController.text.trim(),
      goalsA: int.parse(_goalsAController.text),
      goalsB: int.parse(_goalsBController.text),
      myGoals: int.parse(_myGoalsController.text),
      myAssists: int.parse(_myAssistsController.text),
    );

    final repository = context.read<MatchRepository>();
    if (_editingMatch == null) {
      await repository.addMatch(entry);
    } else {
      await repository.updateMatch(entry);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }
}
