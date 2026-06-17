-- =============================================================
-- SACPA Terrain — schéma Supabase (table + Row Level Security)
-- À exécuter dans : Supabase Dashboard > SQL Editor > New query
-- =============================================================

-- 1) Table des fiches d'intervention
create table if not exists public.interventions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  animal_type text not null check (animal_type in ('Chien', 'Chat', 'Autre')),
  commune text not null,
  intervention_date date not null,
  urgency_level text not null check (urgency_level in ('Faible', 'Moyen', 'Élevé')),
  description text check (char_length(description) <= 500),
  created_at timestamptz not null default now()
);

-- Index utile pour le tri "plus récentes en premier"
create index if not exists interventions_user_date_idx
  on public.interventions (user_id, intervention_date desc, created_at desc);

-- 2) Activation de la Row Level Security
alter table public.interventions enable row level security;

-- 3) Policies : un agent ne voit / modifie / supprime que ses propres fiches
drop policy if exists "interventions_select_own" on public.interventions;
create policy "interventions_select_own"
  on public.interventions for select
  using (auth.uid() = user_id);

drop policy if exists "interventions_insert_own" on public.interventions;
create policy "interventions_insert_own"
  on public.interventions for insert
  with check (auth.uid() = user_id);

drop policy if exists "interventions_update_own" on public.interventions;
create policy "interventions_update_own"
  on public.interventions for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "interventions_delete_own" on public.interventions;
create policy "interventions_delete_own"
  on public.interventions for delete
  using (auth.uid() = user_id);

-- =============================================================
-- Optionnel : si vous voulez désactiver la confirmation d'email
-- pour les comptes de test, allez dans
-- Authentication > Providers > Email > "Confirm email" (désactiver)
-- pour pouvoir vous connecter immédiatement après inscription.
-- =============================================================

-- =============================================================
-- Diagnostic : "j'ai des données dans la table mais la liste de
-- l'app est vide".
--
-- Cause la plus fréquente : des lignes ont été insérées à la main
-- (Table Editor) sans que leur colonne user_id corresponde à
-- l'auth.uid() du compte avec lequel vous êtes connecté dans l'app.
-- La RLS masque alors ces lignes pour ce compte, ce qui est le
-- comportement normal et attendu.
--
-- Pour vérifier : exécutez ces deux requêtes dans le SQL Editor
-- (elles s'exécutent avec des droits élevés, donc visibles même si
-- la RLS bloquerait normalement l'accès) :

-- 1) Voir tous les comptes existants et leur id
-- select id, email from auth.users;

-- 2) Voir toutes les fiches et le user_id auquel elles sont
--    rattachées, pour comparer avec l'id ci-dessus
-- select id, user_id, animal_type, commune, intervention_date from public.interventions;

-- Si les user_id ne correspondent à aucun compte avec lequel vous
-- testez l'app, mettez-les à jour (en remplaçant la valeur) :
-- update public.interventions set user_id = 'UUID_DU_COMPTE_DE_TEST' where id = 'UUID_DE_LA_FICHE';
-- =============================================================
