# WAMI — application client (iOS et Android)

« Trouvez où sortir. WAMI vous y emmène. » Code Flutter de l'app client, construit à partir du prototype et du cahier des charges (document « WAMI — Cahier des charges »).

L'app contient tous les écrans du prototype (46), répartis en 8 lots :

| Lot | Contenu |
|---|---|
| 0 | Socle : thème clair, sombre ou automatique ; couche adaptative iOS/Android ; navigation à 4 onglets et bouton Bouger ; session ; galerie des composants |
| 1 | Premiers pas : intro animée, Bienvenue, Code SMS, Dernière étape, Envies, Localisation, mode sans compte (RG-61), utilisateur déjà inscrit (RG-62) |
| 2 | Découvrir : fil, stories, plein écran façon story, publication et commentaires, fiche lieu (affluence par heure), événement et achat de pass |
| 3 | Carte vivante (affluence maintenant, à 20 h, à 22 h), recherche, notifications, proposer un lieu |
| 4 | Bouger : Y aller, recherche du chauffeur, course en direct, arrivée et prix divisé entre présents, partage, sortie planifiée, sortie de groupe, invitation, paiement Mobile Money |
| 5 | Bus Bénin (recherche, place, paiement, billet, bus en direct), livraison (colis en ville, de ville à ville, restaurant, suivi), hébergement (hôtels, appartements) |
| 6 | Communauté : mon profil, profil d'un autre, établissement, messages et demandes, conversation, signalement anonyme |
| 7 | Compte : mes sorties, pass d'événement (code QR, transfert), portefeuille et points, vérification du profil, réglages complets |

## Démarrer

```bash
bash tool/setup.sh        # crée android/ et ios/, applique permissions et réglages
flutter run               # serveur simulé par défaut
```

Le serveur simulé permet de tester tout le parcours :

| Situation | Valeur à saisir |
|---|---|
| Code juste | `482913` |
| Numéro déjà inscrit (RG-62, va directement à Découvrir) | un numéro qui finit par `00` |
| Numéro suspendu | un numéro qui finit par `99` |
| Trop d'essais | 5 codes faux de suite |
| Paiement Mobile Money refusé | un numéro de paiement qui finit par `13` |

Pour brancher la vraie API :

```bash
flutter run --dart-define=WAMI_FAKE_BACKEND=false --dart-define=WAMI_API_URL=https://api.wami.bj/v1
```

En production, ajouter `--dart-define=WAMI_DEV_TOOLS=false`. Cela masque la galerie et le choix iPhone/Android dans les Réglages.

## Une identité, deux comportements

Le design WAMI est le même sur les deux systèmes :
- couleurs, titres en Unbounded, icônes, photos ;
- bouton « Y aller », intro animée.

Les comportements suivent les habitudes de chaque système :

| Élément | iPhone | Android |
|---|---|---|
| Police du texte | SF Pro (système) | Roboto (système) |
| Grand titre de page | `CupertinoSliverNavigationBar`, verre flouté | `SliverAppBar.large`, teinte au défilement |
| Barre d'onglets | capsule flottante en verre, se réduit au défilement | même capsule, **opaque** (le flou coûte cher sur les téléphones d'entrée de gamme) |
| Retour | balayage depuis le bord gauche | geste retour prédictif (Android 14+) |
| Alertes, menus | `CupertinoAlertDialog`, `CupertinoActionSheet` | `AlertDialog`, panneau du bas Material 3 |
| Segments, cases, interrupteurs | contrôles iOS | contrôles Material 3 |
| Boutons | `CupertinoButton` (s'éclaircit à la pression) | `FilledButton` (onde) |
| Code SMS | suggestion « Depuis Messages » au-dessus du clavier | suggestion du clavier Google, sans permission SMS |
| Retours tactiles | impacts fins | clic de sélection |

**Règle :** les écrans n'écrivent jamais « si iOS… ». Ils utilisent les composants de `lib/core/adaptive/`, qui choisissent leur version selon `Theme.of(context).platform`. Les tests vérifient donc les deux rendus.

**Pour comparer les deux rendus sur un même téléphone :** Profil › Réglages › Développement › Rendu.

## Structure

```
lib/
  app/            démarrage, injection (get_it), navigation (go_router)
  core/
    adaptive/     composants iOS/Android : barres, onglets, boutons, fenêtres…
    theme/        couleurs, textes, thèmes, clair/sombre/automatique
    session/      connexion, RG-61 (requireAccount)
    network/      client HTTP, jeton
    storage/      préférences, jeton sécurisé (Keychain / Keystore)
    widgets/      icônes WAMI, champ, moto d'attente, illustrations
  features/
    onboarding/   domain / data / presentation (lot 1)
    discover/     aperçu de Découvrir (le fil complet arrive au lot 2)
    settings/     affichage et outils de développement
    dev_gallery/  galerie des composants
```

Chaque fonctionnalité suit la Clean Architecture : `domain` → `data` → `presentation` (Cubits).

## Données de démonstration

Toutes les sources de données passent par des interfaces (`domain`). Pour l'instant, elles ont des implémentations simulées (`data/fake_*`), enregistrées dans `lib/app/di.dart`.

Brancher l'API consiste à écrire, pour chaque interface, une implémentation distante qui suit les routes de la section 12 du cahier des charges. Les écrans ne changent pas.

- **Lieux et événements :** ils sont réels (Fidjrossè, Ganvié, Dantokpa, Place de l'Amazone, WeLovEya 2026, Vodun Days 2027). En revanche, **les prix des pass sont fictifs** tant que les organisateurs n'ont pas confirmé (à valider).
- **Données fictives :** compagnies de bus (« Compagnie A, B, C »), hôtels, restaurants, chauffeurs, conversations.
- **Ce qui est dessiné en attendant mieux :**
  - les cartes sont des cartes stylisées, en attendant le fournisseur de cartes (à valider) ;
  - les codes QR sont des codes de démonstration, en attendant un vrai encodeur ;
  - l'appareil photo et la galerie sont simulés, en attendant le paquet de sélection d'images (à valider).

## Stores et permissions

- **Position :** pendant l'utilisation seulement. Pas de position en arrière-plan, qui est réservée à WAMI Pro.
- **SMS :** aucune permission SMS. Le code est proposé par le clavier.
- **Contacts :** « Retrouver mes amis » enregistre seulement le souhait. L'accès sera demandé au moment de l'utiliser, jamais pendant l'inscription.
- **Affichage :** bord à bord (obligatoire pour Android 15), portrait.

## Tests

```bash
flutter analyze
flutter test
```

Les tests couvrent trois choses :
- chaque composant adaptatif dans ses deux rendus, iPhone et Android ;
- les Cubits des premiers pas ;
- les règles métier : numéro béninois, RG-01, RG-62, essais du code.

## À valider

- Identifiant de l'app sur les stores (`bj.wami.client` proposé dans `tool/setup.sh`).
- URL de l'API.
- Texte des conditions d'utilisation (juriste).
- Liste des villes proposées.
- Les 12 envies.
