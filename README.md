# SACPA Terrain — Mini-PWA de saisie terrain

Application Flutter + Supabase répondant au test technique "Mini-PWA de
saisie terrain avec authentification" (Groupe SACPA / TARAM Group).

## ⚠️ À savoir avant de commencer

Le test demande explicitement l'usage de **FlutterFlow** (un outil
no-code/low-code en ligne). FlutterFlow ne s'exporte pas sous forme de
code source classique depuis un environnement comme celui-ci : les
écrans, l'auth et les requêtes Supabase s'y configurent via son éditeur
visuel web.

Ce que vous avez ici est donc un **projet Flutter "natif" équivalent**,
écrit à la main, qui respecte exactement le même cahier des charges
fonctionnel (auth Supabase, formulaire "Fiche d'intervention", RLS,
liste, déploiement PWA). Deux options s'offrent à vous :

1. **Le livrer tel quel** comme application Flutter/Supabase si le
   recruteur accepte une implémentation "code" plutôt que FlutterFlow
   strictement — beaucoup d'entreprises acceptent cette équivalence
   tant que le résultat fonctionnel et la stack (Flutter + Supabase)
   sont respectés.
2. **Vous en servir de plan détaillé** pour recréer les mêmes écrans,
   le même schéma de données et les mêmes policies RLS directement
   dans l'éditeur FlutterFlow, si l'outil est imposé sans exception.

Le test précise aussi que vous serez interrogé sur votre **méthode**
en entretien technique : prenez le temps de comprendre chaque fichier
avant l'envoi, l'authentification, la RLS et la validation des champs
sont les points qui seront vraisemblablement creusés.

## Stack

- Flutter (Material 3) — multiplateforme, build web pour la PWA
- Supabase (Auth + Postgres + RLS) via le package `supabase_flutter`

## Structure du projet

```
lib/
  config/supabase_config.dart      # URL + clé publique Supabase
  models/intervention.dart         # Modèle de données "fiche d'intervention"
  services/auth_service.dart       # Inscription / connexion / déconnexion
  services/intervention_service.dart # Lecture/écriture des fiches
  screens/auth_screen.dart         # Écran connexion + inscription
  screens/home_screen.dart         # Liste des interventions de l'agent
  screens/intervention_form_screen.dart # Formulaire "Fiche d'intervention"
  widgets/intervention_card.dart   # Carte d'affichage d'une fiche
  main.dart                        # Init Supabase + redirection auth
supabase/schema.sql                # Table + policies RLS à exécuter
web/manifest.json                  # Manifest PWA personnalisé
```

## 1. Configurer le projet Supabase

1. Connectez-vous sur [supabase.com](https://supabase.com) avec le
   projet déjà créé (URL et clé déjà renseignées dans
   `lib/config/supabase_config.dart`).
2. Allez dans **SQL Editor**, collez le contenu de
   `supabase/schema.sql` puis exécutez-le. Cela crée :
   - la table `interventions` (clé étrangère vers `auth.users`),
   - les contraintes sur les listes déroulantes et la description
     (500 caractères max),
   - la Row Level Security : chaque agent ne voit/modifie que ses
     propres fiches.
3. (Optionnel, pratique pour les tests) Dans **Authentication >
   Providers > Email**, désactivez "Confirm email" pour pouvoir vous
   connecter immédiatement après l'inscription sans passer par un
   email de confirmation.

## 2. Récupérer le squelette Flutter complet

Ce livrable contient uniquement le **code applicatif** (`lib/`), le
`pubspec.yaml`, le schéma SQL et un `manifest.json` personnalisé — pas
les dossiers de plateforme (`android/`, `ios/`, `web/index.html`,
icônes…) qui sont générés automatiquement par le SDK Flutter et
spécifiques à la machine qui les génère.

```bash
# 1. Générer un squelette de projet vide (toutes plateformes incluses)
flutter create sacpa_terrain_pwa
cd sacpa_terrain_pwa

# 2. Remplacer le contenu généré par celui de ce livrable :
#    copiez/écrasez lib/, pubspec.yaml, supabase/, web/manifest.json
#    ET web/index.html par-dessus la structure que flutter create
#    vient de générer (web/index.html contient une correction
#    nécessaire, voir "Dépannage" ci-dessous).

# 3. Récupérer les dépendances
flutter pub get
```

## 3. Lancer en local

```bash
flutter run -d chrome
```

Créez un compte (email / mot de passe), connectez-vous, créez une
fiche d'intervention, vérifiez qu'elle apparaît dans la liste, puis
déconnectez-vous pour vérifier la redirection vers l'écran de
connexion.

## 4. Build et déploiement PWA

```bash
flutter build web --release
```

Le dossier `build/web/` généré est votre PWA, installable depuis un
navigateur. Déployez-le sur l'hébergeur de votre choix, par exemple :

- **Netlify** : glisser-déposer le dossier `build/web` sur
  app.netlify.com/drop (le plus rapide, aucun compte requis pour
  tester).
- **Vercel** ou **Firebase Hosting** : `vercel deploy` /
  `firebase deploy` après config minimale.
- **GitHub Pages** : pousser `build/web` sur une branche `gh-pages`.

Une fois en ligne (en HTTPS), l'app est installable comme PWA depuis
le navigateur (icône "Installer l'application" / "Ajouter à l'écran
d'accueil").

## 5. Créer un compte de test pour le recruteur

Avant l'envoi, créez vous-même un compte (ex.
`recruteur.test@exemple.com` / un mot de passe simple) via l'écran
d'inscription de l'app déployée, et ajoutez-y une ou deux fiches
d'exemple, puis transmettez ces identifiants comme demandé dans le
livrable.

## Dépannage

### Erreur "Passkeys Web SDK not loaded" au lancement web

```
Error: Passkeys Web SDK not loaded. Please include the Passkeys Web SDK
(bundle.js) in your HTML file...
```

`supabase_flutter` embarque depuis ses dernières versions un support de
connexion par passkey (via le package `gotrue` -> `passkeys`), même si
on ne l'utilise pas ici. Sur le web, ce plugin exige qu'un script JS
soit chargé dans `web/index.html`, sinon il fait planter l'app au
démarrage.

**Fix** : utilisez le `web/index.html` fourni dans ce livrable (il
contient déjà la balise requise), ou ajoutez ceci manuellement dans le
`<head>` de votre `web/index.html` :

```html
<script
  src="https://github.com/corbado/flutter-passkeys/releases/download/2.4.0/bundle.js"
  type="application/javascript"
></script>
```

Puis relancez `flutter run -d chrome`.

(Si votre réseau ne peut pas accéder à GitHub Releases, vous pouvez
télécharger ce `bundle.js` et l'auto-héberger dans `web/`, puis changer
le `src` en `bundle.js`.)

### "This application is not configured to build on the web"

Le support web n'a pas encore été ajouté au projet généré. Lancez
`flutter create .` à la racine du projet (cela ajoute `web/`,
`android/`, `ios/`... sans toucher à votre code dans `lib/`), puis
réessayez `flutter run -d chrome`.

## Points couverts par rapport au cahier des charges

- **Auth (A)** : inscription/connexion par email/mot de passe via
  Supabase Auth ; redirection automatique vers la connexion si non
  authentifié (`AuthGate` dans `main.dart`) ; bouton de déconnexion
  dans `HomeScreen`.
- **Formulaire (B)** : les 5 champs demandés avec les bons types
  (listes déroulantes, date, texte multiligne 500 caractères max) et
  validation visible avant soumission (`intervention_form_screen.dart`),
  y compris le refus d'une date dans le futur.
- **Persistance & sécurité (C)** : table `interventions` liée à
  `auth.users`, RLS activée avec policies select/insert/update/delete
  restreintes à `auth.uid() = user_id` (`supabase/schema.sql`).
- **Liste & déploiement (D)** : liste triée par date d'intervention
  puis date de création décroissantes (`intervention_service.dart`),
  build web Flutter = PWA installable nativement (service worker +
  manifest générés par `flutter build web`).
