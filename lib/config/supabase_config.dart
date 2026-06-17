/// Clés publiques du projet Supabase.
///
/// La "publishable key" (anciennement appelée "anon key") est conçue pour
/// être embarquée côté client : elle ne donne aucun accès privilégié.
/// La sécurité réelle des données est assurée par les règles
/// Row Level Security (RLS) définies sur chaque table dans Supabase
/// (voir supabase/schema.sql).
class SupabaseConfig {
  static const String url = 'https://owjybyiiceptzfgnuyxf.supabase.co';
  static const String anonKey =
      'sb_publishable_Ewjz-EeCRmdNLfxWfzZ-QQ_R2zk9z5T';
}
