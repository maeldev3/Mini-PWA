import 'package:flutter/material.dart';

import '../models/intervention.dart';
import '../services/auth_service.dart';
import '../services/intervention_service.dart';

class InterventionFormScreen extends StatefulWidget {
  const InterventionFormScreen({super.key});

  @override
  State<InterventionFormScreen> createState() =>
      _InterventionFormScreenState();
}

class _InterventionFormScreenState extends State<InterventionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _communeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _interventionService = InterventionService();
  final _authService = AuthService();

  String? _animalType;
  String? _urgencyLevel;
  DateTime? _interventionDate;
  bool _isSaving = false;
  bool _dateTouched = false;
  String? _errorMessage;

  static const _animalOptions = ['Chien', 'Chat', 'Autre'];
  static const _urgencyOptions = ['Faible', 'Moyen', 'Élevé'];

  @override
  void dispose() {
    _communeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String? get _dateError {
    if (!_dateTouched) return null;
    if (_interventionDate == null) {
      return "La date d'intervention est obligatoire";
    }
    if (_interventionDate!.isAfter(DateTime.now())) {
      return 'La date ne peut pas être dans le futur';
    }
    return null;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _interventionDate ?? now,
      firstDate: DateTime(now.year - 5),
      // On empêche déjà la sélection d'une date future dans le picker.
      lastDate: now,
    );
    setState(() {
      _dateTouched = true;
      if (picked != null) _interventionDate = picked;
    });
  }

  Future<void> _submit() async {
    setState(() => _dateTouched = true);

    final formValid = _formKey.currentState!.validate();
    final dateValid = _dateError == null && _interventionDate != null;

    if (!formValid || !dateValid) {
      setState(() => _errorMessage = 'Merci de corriger les champs en erreur.');
      return;
    }

    final userId = _authService.currentUser?.id;
    if (userId == null) {
      setState(() => _errorMessage = 'Session expirée, reconnectez-vous.');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final intervention = Intervention(
        userId: userId,
        animalType: _animalType!,
        commune: _communeController.text.trim(),
        interventionDate: _interventionDate!,
        urgencyLevel: _urgencyLevel!,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
      );
      await _interventionService.createIntervention(intervention);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      setState(() => _errorMessage = "Erreur lors de l'enregistrement : $e");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Fiche d'intervention")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  value: _animalType,
                  decoration: const InputDecoration(
                    labelText: "Type d'animal *",
                    border: OutlineInputBorder(),
                  ),
                  items: _animalOptions
                      .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                      .toList(),
                  onChanged: (value) => setState(() => _animalType = value),
                  validator: (value) => value == null
                      ? "Le type d'animal est obligatoire"
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _communeController,
                  decoration: const InputDecoration(
                    labelText: "Commune d'intervention *",
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'La commune est obligatoire';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: _pickDate,
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: "Date d'intervention *",
                      border: const OutlineInputBorder(),
                      suffixIcon: const Icon(Icons.calendar_today),
                      errorText: _dateError,
                    ),
                    child: Text(
                      _interventionDate == null
                          ? 'Sélectionner une date'
                          : '${_interventionDate!.day.toString().padLeft(2, '0')}/'
                              '${_interventionDate!.month.toString().padLeft(2, '0')}/'
                              '${_interventionDate!.year}',
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _urgencyLevel,
                  decoration: const InputDecoration(
                    labelText: "Niveau d'urgence *",
                    border: OutlineInputBorder(),
                  ),
                  items: _urgencyOptions
                      .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                      .toList(),
                  onChanged: (value) => setState(() => _urgencyLevel = value),
                  validator: (value) => value == null
                      ? "Le niveau d'urgence est obligatoire"
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description (optionnel)',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  maxLines: 4,
                  maxLength: 500,
                  validator: (value) {
                    if (value != null && value.length > 500) {
                      return '500 caractères maximum';
                    }
                    return null;
                  },
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _isSaving ? null : _submit,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Enregistrer la fiche'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
