import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/intervention.dart';

/// Lit/écrit les fiches d'intervention dans Supabase.
///
/// Le filtrage par utilisateur (.eq('user_id', ...)) est fait ici par
/// confort côté client, mais la sécurité réelle est garantie par les
/// policies RLS côté base de données (voir supabase/schema.sql) : même en
/// cas d'erreur côté client, un agent ne peut techniquement pas lire ou
/// modifier les fiches d'un autre agent.
class InterventionService {
  final SupabaseClient _client = Supabase.instance.client;

  static const String table = 'interventions';

  Future<List<Intervention>> getMyInterventions() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final data = await _client
        .from(table)
        .select()
        .eq('user_id', userId)
        .order('intervention_date', ascending: false)
        .order('created_at', ascending: false);

    return (data as List)
        .map((row) => Intervention.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  Future<void> createIntervention(Intervention intervention) async {
    await _client.from(table).insert(intervention.toInsertMap());
  }
}
