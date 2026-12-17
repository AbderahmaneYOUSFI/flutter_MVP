# MIAGED – TP2 Développement Mobile (MIAGE IA2)

Application Flutter permettant de s'inscrire à des activités : consulter la liste des activités, voir leur détail, les ajouter à un panier, gérer son profil et ajouter une nouvelle activité dont la catégorie est détectée automatiquement par une IA à partir de l'image.

Les données sont stockées dans **Firebase Cloud Firestore**.

L'application a été testée sur un vrai téléphone Android (**OnePlus 10**, Android 15) : voir les [captures d'écran](#8-captures-décran) et les [tests réalisés](#9-tests-réalisés-sur-téléphone).

**Sommaire**

1. [Comptes de test](#1-comptes-de-test)
2. [Ce qui a été réalisé](#2-ce-qui-a-été-réalisé)
3. [Démarche de travail](#3-démarche-de-travail)
4. [Modèle de données (Firestore)](#4-modèle-de-données-firestore)
5. [Détail par User Story](#5-détail-par-user-story)
6. [Installation et lancement](#6-installation-et-lancement)
7. [Limites connues](#7-limites-connues)
8. [Captures d'écran](#8-captures-décran)
9. [Tests réalisés sur téléphone](#9-tests-réalisés-sur-téléphone)

---

## 1. Comptes de test

| Login | Password |
|-------|----------|
| `user1` | `password1` |
| `user2` | `password2` |

---

## 2. Ce qui a été réalisé

| User Story | Statut |
|---|---|
| US#1 – [MVP] Interface de login | Fait |
| US#2 – [MVP] Liste des activités | Fait |
| US#3 – [MVP] Détail d'une activité | Fait |
| US#4 – [MVP] Le panier | Fait |
| US#5 – [MVP] Profil utilisateur | Fait |
| US#6 – Ajouter une nouvelle activité (IA) | Fait |

Je me suis volontairement limité à ce que demandent les critères d'acceptance. Le sujet parle d'un **MVP** : l'idée est d'obtenir un produit qui fonctionne avec le minimum d'effort, donc je n'ai ajouté ni écran, ni bouton, ni option qui ne soit pas demandé (pas d'inscription, pas de paiement, pas de filtre, etc.). Les seuls petits ajouts sont deux messages de confirmation en bas de l'écran (« Ajouté au panier » et « Profil enregistré »), qui ne sont pas des boutons.

---

## 3. Démarche de travail

### 3.1 Lecture du sujet et découpage en écrans

Avant de coder, j'ai relu les User Stories pour lister les écrans à développer et, pour chacun, les opérations faites sur la base de données. Cela m'a permis de voir rapidement quelles collections Firestore seraient nécessaires.

| # | Écran | Lecture | Modification | Suppression | Ajout |
|---|---|---|---|---|---|
| 1 | Login | X | | | |
| 2 | Liste des activités | X | | | |
| 3 | Détail d'une activité | (X) | | | X (panier) |
| 4 | Panier | X | | X | |
| 5 | Profil | X | X | | |
| 6 | Création d'activité | | | | X |

Le (X) du détail signifie que l'activité est déjà chargée par la liste : on la transmet directement à la page de détail au lieu de refaire une requête.

### 3.2 Ordre de développement

Je n'ai pas suivi l'ordre des US du sujet. J'ai préféré commencer par **la fonctionnalité principale de l'application, la liste des activités**, car c'est le cœur du produit et c'est elle qui conditionne le modèle de données des activités.

1. **US#2 – Liste des activités** : modèle `Activity`, lecture de la collection `activities`, barre de navigation à 3 onglets. Pour avancer sans login, j'ai temporairement « codé en dur » l'utilisateur `user1`.
2. **US#3 – Détail** : la page reçoit l'activité cliquée et permet de l'ajouter au panier de l'utilisateur.
3. **US#4 – Panier** : lecture du panier, calcul du total, suppression.
4. **US#1 – Login** : arrivé au profil, je me suis rendu compte que le bouton « Se déconnecter » devait ramener à la page de login, qui n'existait pas encore. J'ai donc fait le login à ce moment-là, ce qui m'a aussi permis de supprimer l'utilisateur codé en dur.
5. **US#5 – Profil** : affichage et modification des informations de l'utilisateur, déconnexion.
6. **US#6 – Ajout d'une activité avec IA** : partie bonus, faite une fois le MVP terminé.

Un commit a été fait à la fin de chaque User Story, l'historique Git reflète donc cet ordre.

### 3.3 Organisation du code

```
lib/
├── main.dart                      initialisation Firebase + lancement sur la page de login
├── firebase_options.dart          configuration Firebase (générée par flutterfire)
├── models/
│   └── activity.dart              modèle d'une activité + conversion depuis Firestore
├── pages/
│   ├── login_page.dart            US#1
│   ├── home_page.dart             BottomNavigationBar (Activités / Panier / Profil)
│   ├── activities_page.dart       US#2
│   ├── activity_detail_page.dart  US#3
│   ├── cart_page.dart             US#4
│   ├── profile_page.dart          US#5
│   └── add_activity_page.dart     US#6
├── services/
│   └── category_detector.dart     US#6 : détection de la catégorie par IA
└── widgets/
    └── activity_image.dart        affichage d'une image d'activité (URL ou base64)
```

J'ai gardé une structure simple : une page par écran, un seul modèle (l'activité, utilisée par plusieurs écrans) et un service pour isoler la partie IA. Pour un projet de cette taille, je n'ai pas jugé utile d'ajouter une gestion d'état (Provider, Bloc…) : l'identifiant de l'utilisateur connecté est simplement passé d'une page à l'autre.

---

## 4. Modèle de données (Firestore)

```
users (collection)
 └── user1 (document, id = login)
      ├── password   : "password1"
      ├── birthday   : "12/12/1993"
      ├── address    : "Promenade des anglais"
      ├── postalCode : "06000"
      ├── city       : "Nice"
      └── cart (sous-collection)
           └── <id de l'activité>
                ├── image, title, location, price

activities (collection)
 └── <id auto>
      ├── image     : URL ou image en base64
      ├── title     : "Cours de surf"
      ├── category  : "Sport"
      ├── location  : "Biarritz"
      ├── maxPeople : 8        (nombre)
      └── price     : 45       (nombre)
```

Quelques choix :

- **Le login est l'identifiant du document utilisateur**, comme dans l'exemple du sujet. La vérification du login se fait donc avec une simple lecture du document, puis une comparaison du mot de passe.
- **Le panier est une sous-collection de l'utilisateur.** Chaque utilisateur a ainsi son propre panier. L'id du document dans le panier est l'id de l'activité, ce qui évite d'ajouter deux fois la même activité. Je recopie dans le panier les champs à afficher (image, titre, lieu, prix) pour ne pas avoir à relire chaque activité.
- La liste des activités et le panier utilisent des `StreamBuilder` : l'écran se met à jour tout seul quand la base change (suppression dans le panier → le total se recalcule, nouvelle activité ajoutée → elle apparaît dans la liste).

---

## 5. Détail par User Story

Pour chaque critère d'acceptance, j'indique comment je l'ai réalisé et dans quel fichier (tous les fichiers sont dans `lib/pages/` sauf mention contraire).

### US#1 – Login

| Critère | Réalisation | Fichier |
|---|---|---|
| #1 headerBar + 2 champs + 1 bouton | `main.dart` ouvre directement `LoginPage`, qui a une `AppBar` avec le nom de l'application « MIAGED », deux `TextField` et un `ElevatedButton` | `lib/main.dart`, `login_page.dart` |
| #2 Champs Login et Password | Libellés `Login` et `Password` | `login_page.dart` |
| #3 Password obfusqué | `obscureText: true` | `login_page.dart` |
| #4 Libellé « Se connecter » | Texte du bouton | `login_page.dart` |
| #5 Vérification en base | Lecture du document `users/<login>` puis comparaison du champ `password`. Si c'est bon, `pushReplacement` vers la page d'accueil (on ne peut pas revenir au login avec le bouton retour). Sinon, `debugPrint('Connexion refusée pour "<login>"')` et on reste sur la page. L'appel Firestore est dans un `try/catch` | `login_page.dart` |
| #6 Champs vides | Si un des champs est vide, on affiche `Connexion : login ou mot de passe vide` dans la console et on ne fait pas de requête | `login_page.dart` |

### US#2 – Liste des activités

| Critère | Réalisation | Fichier |
|---|---|---|
| #1 BottomNavigationBar à 3 entrées | `BottomNavigationBar` avec **Activités** (`Icons.local_activity`), **Panier** (`Icons.shopping_basket`) et **Profil** (`Icons.person`) | `home_page.dart` |
| #2 Entrée courante d'une autre couleur | `selectedItemColor: Colors.orange` : l'icône et le texte de l'onglet courant sont orange, les autres restent gris. L'onglet de départ est Activités | `home_page.dart` |
| #3 Liste déroulante | `ListView.builder` | `activities_page.dart` |
| #4 Image, titre, lieu, prix | Chaque ligne est un `ListTile` : image à gauche (widget `ActivityImage`), titre, lieu en sous-titre, prix à droite | `activities_page.dart`, `lib/widgets/activity_image.dart` |
| #5 Clic → détail | `onTap` ouvre `ActivityDetailPage` avec l'activité cliquée | `activities_page.dart` |
| #6 Données de la base | `StreamBuilder` sur la collection `activities`, chaque document est converti avec `Activity.fromFirestore` | `activities_page.dart`, `lib/models/activity.dart` |

### US#3 – Détail

| Critère | Réalisation | Fichier |
|---|---|---|
| #1 Image, titre, catégorie, lieu, nb de personnes max, prix | Affichés les uns sous les autres | `activity_detail_page.dart` |
| #2 Bouton « Retour » | `Navigator.pop` vers la liste. J'ai enlevé la flèche automatique de l'`AppBar` (`automaticallyImplyLeading: false`) pour n'avoir que ce bouton | `activity_detail_page.dart` |
| #2 Bouton « Ajouter au panier » | Écrit l'activité dans `users/<login>/cart/<id de l'activité>` (image, titre, lieu, prix) | `activity_detail_page.dart` |

### US#4 – Panier

| Critère | Réalisation | Fichier |
|---|---|---|
| #1 Liste du panier de l'utilisateur (image, titre, lieu, prix) | `StreamBuilder` sur `users/<login>/cart` : chaque utilisateur voit uniquement son panier | `cart_page.dart` |
| #2 Total général | Somme des champs `price` des documents du panier, affichée en bas de la page | `cart_page.dart` |
| #3 Croix à droite qui retire l'activité | `IconButton` avec `Icons.close` en `trailing`, qui supprime le document dans Firestore. Grâce au `StreamBuilder`, la liste et le total se mettent à jour tout seuls | `cart_page.dart` |
| #4 Aucun autre bouton | La page ne contient que les croix (l'`AppBar` n'a aucune action) | `cart_page.dart` |

### US#5 – Profil

| Critère | Réalisation | Fichier |
|---|---|---|
| #1 Données récupérées en base | Lecture du document `users/<login>` à l'ouverture de l'onglet Profil | `profile_page.dart` |
| #2 Login readonly | `readOnly: true` | `profile_page.dart` |
| #2 Password obfusqué | `obscureText: true` | `profile_page.dart` |
| #2 Anniversaire, adresse, ville | Champs texte simples | `profile_page.dart` |
| #2 Code postal | `keyboardType: TextInputType.number` (clavier numérique) et `FilteringTextInputFormatter.digitsOnly` (refuse tout ce qui n'est pas un chiffre, même en collant du texte) | `profile_page.dart` |
| #3 Bouton « Valider » | Dans l'`AppBar`, comme sur la maquette du sujet : `update` du document `users/<login>` | `profile_page.dart` |
| #4 Bouton « Se déconnecter » | `pushAndRemoveUntil` vers `LoginPage` : la pile de navigation est vidée, on ne peut pas revenir dans l'application avec le bouton retour | `profile_page.dart` |

### US#6 – Ajout d'une activité (IA)

| Critère | Réalisation | Fichier |
|---|---|---|
| #1 Bouton sur le profil | Bouton **Ajouter une activité** qui ouvre `AddActivityPage` | `profile_page.dart` |
| #2 Image | Zone grise « Choisir une image » : au clic, choix d'une image dans la galerie avec `image_picker` | `add_activity_page.dart` |
| #2 Titre, lieu | Champs texte | `add_activity_page.dart` |
| #2 Catégorie non éditable et automatique | Champ en `readOnly: true`, rempli par `CategoryDetector.detect` dès que l'image est choisie (voir plus bas) | `add_activity_page.dart`, `lib/services/category_detector.dart` |
| #2 Nombre de personnes maximum | Clavier numérique et chiffres uniquement (pas demandé par le sujet, mais sinon la conversion en nombre pourrait échouer) | `add_activity_page.dart` |
| #2 Prix | `keyboardType: TextInputType.number` et `FilteringTextInputFormatter.digitsOnly` | `add_activity_page.dart` |
| #3 Bouton « Valider » | Ajoute un document dans la collection `activities`, puis revient au profil. La nouvelle activité apparaît directement dans la liste | `add_activity_page.dart` |

Quelques précisions :
- Pendant l'analyse de l'image, le champ catégorie affiche « Analyse en cours... ». Tant que l'analyse n'est pas terminée, le bouton **Valider** n'enregistre rien (message dans la console), pour ne pas sauvegarder une activité sans vraie catégorie. Même chose si un champ du formulaire est vide.
- Si l'analyse de l'image échoue (erreur ML Kit), la catégorie vaut `Autre` et l'erreur est affichée dans la console.
- Le nombre de personnes maximum et le prix sont enregistrés comme des **nombres entiers** dans Firestore.

#### Comment fonctionne la partie IA

J'ai utilisé **Google ML Kit – Image Labeling** (package `google_mlkit_image_labeling`, version 1.0.3), avec le modèle de base fourni par ML Kit. Le modèle tourne directement sur le téléphone : il n'y a pas de clé d'API ni de connexion à un service externe.

ML Kit ne connaît pas nos catégories : il renvoie une liste de « labels » en anglais avec un score de confiance (par exemple `Pizza (0.92)`, `Food (0.88)`). J'ai donc ajouté une étape de correspondance dans `lib/services/category_detector.dart` :

1. ML Kit ne renvoie que les labels avec une confiance ≥ 0.5 (`confidenceThreshold: 0.5`) ;
2. on les trie du plus sûr au moins sûr ;
3. pour chaque label, on le passe en minuscules et on le découpe en mots (`Aerospace engineering` → `aerospace`, `engineering`), puis on regarde si un de ces mots fait partie des mots-clés d'une catégorie ;
4. la première correspondance trouvée donne la catégorie. Si aucune ne correspond, la catégorie vaut `Autre`.

Correspondance entre les labels et les catégories (mots-clés recopiés de `category_detector.dart`) :

| Catégorie | Mots-clés |
|---|---|
| Sport | sport, sports, team, stadium, ball, football, soccer, basketball, tennis, swimming, surfing, surfboard, skiing, ski, snowboarding, skateboard, bicycle, cycling, racing, running, gym, rafting, climbing, kayak, helmet |
| Shopping | shopping, shop, store, mall, market, bag, handbag, clothing, shoe, jacket, jeans, dress, sunglasses, outerwear, jewellery, jewelry, shelf |
| Culture | museum, statue, sculpture, painting, art, monument, church, temple, castle, concert, musical, theatre, comics, poster |
| Nature | mountain, beach, lake, forest, tree, sky, flower, river, sea, waterfall, garden, park, plant, cliff, hiking |
| Restauration | food, cuisine, dish, restaurant, pizza, burger, cheeseburger, cake, coffee, wine, drink, meal, bento, fruit, bread |
| Autre | aucun label ne correspond |

Si un même label correspond à plusieurs catégories, c'est la première dans l'ordre du tableau qui est retenue.

Les labels détectés sont affichés dans la console (`Labels ML Kit : ...`), ce qui m'a servi à ajuster la liste de mots-clés pendant les tests.

#### Stockage de l'image

Le sujet parle d'image « uploadée ». La solution habituelle serait Firebase Storage, mais celui-ci demande maintenant le forfait payant (Blaze). J'ai donc choisi de **stocker l'image directement dans Firestore, encodée en base64**. Pour rester sous la limite de 1 Mo par document, l'image est réduite au moment de la sélection (800 px de large, qualité 70 %). Le widget `ActivityImage` affiche aussi bien une URL (activités créées dans la console) qu'une image base64 (activités créées depuis l'application).

#### Images utilisées pour tester l'IA

Test réalisé sur le OnePlus 10, labels relevés dans la console :

| Image | Labels renvoyés par ML Kit (confiance) | Catégorie obtenue |
|---|---|---|
| Photo prise depuis un hublot d'avion (ciel, nuages, aile) | `Sky (0.95)`, `Wing (0.92)`, `Aviation (0.81)`, `Airplane (0.66)`, `Aircraft (0.64)`, `Flap (0.64)`, `Aerospace engineering (0.59)`, `Mountain (0.56)`, `Vehicle (0.52)` | **Nature** |

Le label le plus sûr, `Sky`, contient le mot-clé `sky` associé à la catégorie Nature : c'est donc cette catégorie qui est retenue. Cet exemple montre aussi la limite de l'approche par mots-clés (voir [Limites connues](#7-limites-connues)) : l'image contient un avion, mais c'est le ciel qui l'emporte car il a la meilleure confiance.

Les catégories possibles sont `Sport`, `Shopping`, `Culture`, `Nature`, `Restauration` et `Autre` (aucune correspondance). La liste complète des mots-clés de chaque catégorie se trouve dans `category_detector.dart`.

---

## 6. Installation et lancement

### Prérequis
- Flutter (testé avec Flutter 3.47.7 stable / Dart 3.13)
- Un émulateur ou un téléphone **Android** (ML Kit ne fonctionne pas sur le web)
- Un projet Firebase avec **Cloud Firestore** activé

### Configuration Firebase

Le dépôt contient déjà la configuration de mon projet Firebase (`lib/firebase_options.dart` et `android/app/google-services.json`). L'application se connecte donc directement à ma base Firestore, où les comptes `user1` et `user2` et les activités existent déjà : il n'y a rien à configurer pour la tester.

Pour utiliser un autre projet Firebase, il faut régénérer ces deux fichiers (il faut avoir installé la Firebase CLI et s'être connecté avec `firebase login`) :

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Puis, dans la console Firebase, créer une base Firestore (en mode test pour le TP) et ajouter :
- la collection `users` avec les documents `user1` et `user2` (voir le modèle de données ci-dessus) ;
- la collection `activities` avec quelques activités (le champ `image` contient l'URL d'une image).

Points d'attention lors de la saisie dans la console :
- les noms de champs doivent être écrits exactement comme dans le modèle (`postalCode`, `maxPeople`… en respectant les majuscules) ;
- dans `users`, tous les champs sont de type **string** (y compris `postalCode`, pour garder le `0` de `06000`) ;
- dans `activities`, `maxPeople` et `price` doivent être de type **number** ;
- la sous-collection `cart` n'a pas besoin d'être créée : elle apparaît au premier ajout au panier ;
- en mode test, les règles Firestore expirent au bout de 30 jours : si l'application ne charge plus rien, il faut les prolonger dans l'onglet **Règles**.

### Lancement

Depuis la racine du dépôt, avec un téléphone ou un émulateur Android branché :

```bash
flutter pub get
flutter run
```

### Lancer sur un téléphone Android
1. Activer le mode développeur : **Paramètres → À propos du téléphone**, appuyer 7 fois sur **Numéro de build**.
2. Dans **Options pour les développeurs**, activer **Débogage USB**.
3. Brancher le téléphone en USB (câble qui transfère les données), accepter **Autoriser le débogage USB**.
4. Vérifier que le téléphone est détecté avec `flutter devices`, puis lancer `flutter run`.

Le premier lancement prend quelques minutes (compilation Gradle), les suivants sont beaucoup plus rapides. L'application reste ensuite installée sur le téléphone.

### Dépendances principales

| Package | Version | Rôle |
|---|---|---|
| `firebase_core` | 5.2.0 | initialisation de Firebase |
| `cloud_firestore` | 7.2.0 | lecture / écriture dans la base Firestore |
| `image_picker` | 1.2.4 | choix d'une image dans la galerie (US#6) |
| `google_mlkit_image_labeling` | 1.0.3 | détection des labels de l'image sur le téléphone (US#6) |

Versions indiquées dans `pubspec.yaml` (`^5.2.0`, etc.) et réellement utilisées d'après `pubspec.lock`.

---

## 7. Limites connues

- Les mots de passe sont stockés en clair dans Firestore, comme dans le modèle donné par le sujet. Dans une vraie application, on utiliserait Firebase Authentication.
- Le prix est un nombre entier, car le sujet demande que le champ n'accepte que des chiffres.
- La détection de catégorie dépend des labels génériques de ML Kit et d'une liste de mots-clés : une image ambiguë peut tomber dans la mauvaise catégorie ou dans `Autre`. Un modèle entraîné spécifiquement sur nos catégories (par exemple avec Teachable Machine) donnerait de meilleurs résultats.
- L'application a été pensée et testée pour Android uniquement.
- En cas d'échec de connexion, seul un message est affiché dans la console : c'est le minimum demandé par le critère d'acceptance #5 de l'US#1, il n'y a pas de message à l'écran.
- Une même activité ne peut être qu'une seule fois dans le panier : l'ajouter à nouveau ne crée pas de doublon.
- Le panier garde une copie de l'image, du titre, du lieu et du prix au moment de l'ajout : si une activité est modifiée ensuite dans `activities`, le panier n'est pas mis à jour.
- Dans le formulaire d'ajout d'activité, si un champ est vide, rien n'est enregistré et le message n'apparaît que dans la console, pas à l'écran.
- L'anniversaire est un simple champ texte (pas de sélecteur de date ni de vérification du format).
- Les activités sont lues telles quelles depuis Firestore : si `maxPeople` ou `price` est saisi en texte au lieu d'un nombre dans la console, la liste ne peut pas s'afficher correctement.
- Les images ajoutées depuis l'application sont stockées en base64 dans Firestore (voir US#6), ce qui limite leur taille.

---

## 8. Captures d'écran

Captures prises sur le OnePlus 10, connecté avec `user1`.

| Login (US#1) | Liste des activités (US#2) | Détail (US#3) |
|---|---|---|
| <img src="docs/screenshots/1_login.png" width="220"> | <img src="docs/screenshots/2_activites.png" width="220"> | <img src="docs/screenshots/3_detail.png" width="220"> |

| Panier (US#4) | Profil (US#5) | Nouvelle activité (US#6) |
|---|---|---|
| <img src="docs/screenshots/4_panier.png" width="220"> | <img src="docs/screenshots/5_profil.png" width="220"> | <img src="docs/screenshots/6_ajout.png" width="220"> |

---

## 9. Tests réalisés sur téléphone

### Appareil utilisé

| | |
|---|---|
| Téléphone | OnePlus 10 (modèle CPH2415) |
| Système | Android 15 (API 35) |
| Écran | 1080 × 2412 |
| Build | debug, installé en USB avec `flutter run` |
| Flutter | 3.47.7 stable |

### Scénarios testés

| US | Scénario | Résultat |
|---|---|---|
| US#1 | Connexion avec `user1` / `password1` puis `user2` / `password2` | OK : redirection vers la liste des activités |
| US#1 | Connexion avec un mauvais mot de passe | OK : on reste sur la page, `Connexion refusée pour "user1"` dans la console |
| US#2 | Affichage de la liste depuis Firestore (image, titre, lieu, prix) | OK |
| US#2 | L'onglet courant est coloré différemment (orange) | OK |
| US#3 | Clic sur une activité : image, titre, catégorie, lieu, nombre de personnes max, prix | OK |
| US#3 | « Ajouter au panier » | OK : message « Ajouté au panier », activité visible dans le panier |
| US#3 | « Retour » | OK : retour à la liste |
| US#4 | Panier avec 2 activités (10 € + 45 €) | OK : total affiché 55.00 € |
| US#4 | Suppression d'une activité avec la croix | OK : l'activité disparaît, total mis à jour (10.00 €) |
| US#4 | Panier de `user2` | OK : panier vide, chaque utilisateur a son propre panier |
| US#5 | Affichage du profil de `user1` puis de `user2` | OK : données correctes, login non modifiable |
| US#5 | Modification de la ville + « Valider », changement d'onglet puis retour | OK : message « Profil enregistré », la valeur est conservée en base |
| US#5 | « Se déconnecter » | OK : retour à la page de login |
| US#6 | Bouton « Ajouter une activité » sur le profil | OK : ouverture du formulaire |
| US#6 | Choix d'une image dans la galerie | OK : catégorie remplie automatiquement par ML Kit (voir [tableau des images testées](#images-utilisées-pour-tester-lia)) |
