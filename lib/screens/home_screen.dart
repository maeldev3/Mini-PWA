import 'package:flutter/material.dart';

import '../models/intervention.dart';
import '../services/auth_service.dart';
import '../services/intervention_service.dart';
import '../widgets/intervention_card.dart';
import 'intervention_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _interventionService = InterventionService();
  final _authService = AuthService();

  late Future<List<Intervention>> _futureInterventions;

  @override
  void initState() {
    super.initState();
    _futureInterventions = _interventionService.getMyInterventions();
  }

  Future<void> _refresh() async {
    final future = _interventionService.getMyInterventions();
    setState(() {
      _futureInterventions = future;
    });
    await future;
  }

  Future<void> _openNewInterventionForm() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const InterventionFormScreen()),
    );
    if (created == true) {
      await _refresh();
    }
  }

  Future<void> _logout() async {
    await _authService.signOut();
    // AuthGate écoute onAuthStateChange et redirige vers AuthScreen.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes interventions'),
        actions: [
          IconButton(
            tooltip: 'Se déconnecter',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Intervention>>(
          future: _futureInterventions,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return ListView(
                children: [
                  const SizedBox(height: 80),
                  Center(
                    child: Text('Erreur de chargement : ${snapshot.error}'),
                  ),
                ],
              );
            }
            final interventions = snapshot.data ?? [];
            if (interventions.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 80),
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        "Aucune intervention enregistrée.\n"
                        "Appuyez sur \"Nouvelle fiche\" pour en créer une.",
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: interventions.length,
              itemBuilder: (context, index) {
                return InterventionCard(intervention: interventions[index]);
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNewInterventionForm,
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle fiche'),
      ),
    );
  }
}
