# WAMI — application client (iOS et Android)

« Trouvez où sortir. WAMI vous y emmène. » Code Flutter de l'app client, construit à partir du prototype et du cahier des charges (document « WAMI — Cahier des charges »).

L'app suit la **v4** du prototype (page « Client v4 · Tous les parcours » du canvas) et la section 5 du cahier des charges.

## Navigation v4

La barre du bas flotte au-dessus du contenu, sur les cinq racines :

| Place | Écran | Adresse |
|---|---|---|
| 1 | **Fil** (accueil) : publications « ticket de sortie » avec Y aller, Billet ou Refaire, pouls de la ville, sortie de groupe, événement | `/fil` |
| 2 | **Lieux** : carte vivante, affluence maintenant, à 20 h, à 22 h | `/carte` |
| centre | **Partir** : « Où vas-tu ? », puis en ville, entre villes, colis, repas, logement, en groupe | `/partir` |
| 3 | **Activités** : courses, commandes, colis, billets, réservations, avec leur étape (RG-71) | `/activites` |
| 4 | **Moi** : profil, portefeuille, réglages | `/profil` |

La page d'un lieu est le pivot des services : elle n'affiche que les actions possibles pour ce lieu (y aller, se faire livrer, billet, réserver, à plusieurs ; RG-67). Une publication d'ami se refait en deux touches (`/refaire/:postId`, RG-65).

Les 49 écrans du prototype v4 sont en code, parcours par parcours :

| Parcours | Écrans | Adresses principales |
|---|---|---|
| 1 · Premiers pas | Bienvenue, Numéro (18 ans et conditions), Code, Identité et pseudo, Envies, Autorisations | `/bienvenue`, `/numero`, `/code`, `/identite`, `/envies`, `/autorisations` |
| 2 · Communauté | Fil, Publication, Personne, Messages, Notifications, Recherche, Publier | `/fil`, `/publication/:id`, `/u/:id`, `/messages/:id`, `/notifications`, `/recherche`, `/partager` |
| 3 · Lieux | Lieux, Lieu, Événement, Billet, Proposer un lieu | `/carte`, `/lieu/:id`, `/evenement/:id`, `/billet/:id`, `/proposer-lieu` |
| 4 · Course | Partir, Choisir le véhicule (moto à VIP), Recherche du chauffeur, Course, Arrivée, Refaire | `/partir`, `/y-aller/:id`, `/recherche-chauffeur`, `/course`, `/arrivee`, `/refaire/:id` |
| 5 · Groupe | Organiser, Invitation, Point de rendez-vous, Partage des frais | `/groupe`, `/invitation/:id`, `/rendez-vous/:id`, `/partage-frais/:id` |
| 6 · Bus | Recherche, Départs, Place, Paiement, Billet | `/bus`, `/bus/departs`, `/bus/places/:id`, `/bus/paiement`, `/bus/billet/:id` |
| 7 · Repas | Repas, Menu, Panier, Suivi | `/repas`, `/menu/:id`, `/panier`, `/livraison/suivi/:id` |
| 8 · Colis | Envoyer un colis, Suivi | `/livraison`, `/livraison/suivi/K-…` |
| 9 · Hébergement | Recherche, Résultats sur la carte, Logement, Réservation | `/hebergement`, `/hebergement/carte`, `/hebergement/:id`, `/reservation/:id` |
| 10 · Compte | Activités, Portefeuille, Recharger, Moi, Réglages, Aide | `/activites`, `/portefeuille`, `/recharger`, `/profil`, `/reglages`, `/aide` |

Écrans ajoutés avec la v4 :

| Parcours | Écran | Adresse |
|---|---|---|
| 5 · Sortie de groupe | Point de rendez-vous | `/rendez-vous/:id` |
| 5 · Sortie de groupe | Partage des frais à l'arrivée | `/partage-frais/:id` |
| 7 · Repas | Panier (adresse, heure, code promo) | `/panier` |
| 9 · Hébergement | Résultats sur la carte | `/hebergement/carte` |
| 9 · Hébergement | Réservation confirmée, puis comment y aller | `/reservation/:stayId` |
| 10 · Compte | Recharger le portefeuille | `/recharger` |
| 10 · Compte | Aide et sécurité (117, 118, 112, contacts de confiance, signalement) | `/aide` |

Les appels (secours, chauffeur) ouvrent le composeur du téléphone avec `url_launcher` ; l'utilisateur lance l'appel lui-même.

Les anciennes adresses de la v2 (`/decouvrir`, `/sorties`, `/bouger`, `/consentement`, `/localisation`, `/livraison?mode=repas`) redirigent vers les nouvelles, pour les liens et notifications déjà envoyés.

## Lots

Les lots de départ (v2) restent valables, avec les noms de la v4 :

| Lot | Contenu |
|---|---|
| 0 | Socle : thème clair, sombre ou automatique ; couche adaptative iOS/Android ; navigation à 4 onglets et bouton central Partir ; session ; galerie des composants |
| 1 | Premiers pas : intro animée, Bienvenue, Code SMS, Dernière étape, Envies, Localisation, mode sans compte (RG-61), utilisateur déjà inscrit (RG-62) |
| 2 | Fil : publications « ticket de sortie », pouls de la ville, plein écran, publication et commentaires, page lieu avec ses actions (affluence par heure), événement et achat de pass |
| 3 | Carte vivante (affluence maintenant, à 20 h, à 22 h), recherche, notifications, proposer un lieu |
| 4 | Partir : Y aller, recherche du chauffeur, course en direct, arrivée et prix divisé entre présents, partage, sortie planifiée, Refaire la sortie d'un ami, sortie de groupe, invitation, paiement Mobile Money |
| 5 | Bus Bénin (recherche, place, paiement, billet, bus en direct), livraison (colis en ville, de ville à ville, restaurant, suivi), hébergement (hôtels, appartements) |
| 6 | Communauté : mon profil, profil d'un autre, établissement, messages et demandes, conversation, signalement anonyme |
| 7 | Compte : mes activités, pass d'événement (code QR, transfert), portefeuille et points, vérification du profil, réglages complets |

## Démarrer

```bash
bash tool/setup.sh        # crée android/ et ios/, applique permissions et réglages
flutter run               # serveur simulé par défaut
```

Le serveur simulé permet de tester tout le parcours :

| Situation | Valeur à saisir |
|---|---|
| Code juste | `482913` |
| Numéro déjà inscrit (RG-62, va directement au Fil) | un numéro qui finit par `00` |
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

**Pour comparer les deux rendus sur un même téléphone :** Moi › Réglages › Développement › Rendu.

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
    discover/     Fil, page lieu, événement, publication
    activities/   Mes activités (onglet)
    mobility/     Partir, Y aller, course, Refaire, groupe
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
