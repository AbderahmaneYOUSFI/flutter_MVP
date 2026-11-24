# MIAGED – TP2 Développement Mobile (MIAGE IA2)

Application Flutter permettant de s'inscrire à des activités : consulter la liste des activités, voir leur détail, les ajouter à un panier, gérer son profil et ajouter une nouvelle activité dont la catégorie est détectée automatiquement par une IA à partir de l'image.

Les données sont stockées dans **Firebase Cloud Firestore**.

L'application a été testée sur un vrai téléphone Android (**OnePlus 10**, Android 15) : voir les [captures d'écran](#8-captures-décran) et les [tests réalisés](#9-tests-réalisés-sur-téléphone).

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

Je me suis volontairement limité à ce que demandent les critères d'acceptance. Le sujet parle d'un **MVP** : l'idée est d'obtenir un produit qui fonctionne avec le minimum d'effort, donc je n'ai ajouté ni écran, ni bouton, ni option qui ne soit pas demandé (pas d'inscription, pas de paiement, pas de filtre, etc.).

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

### US#1 – Login
- AppBar avec le nom de l'application, champs **Login** et **Password** (obfusqué), bouton **Se connecter**.
- Si les champs sont vides, ou si l'utilisateur n'existe pas / le mot de passe est faux, un message est affiché dans la console (`debugPrint`) et on reste sur la page. Les appels à Firestore sont dans un `try/catch` pour que l'application ne plante pas.

### US#2 – Liste des activités
- `BottomNavigationBar` avec **Activités**, **Panier** et **Profil**. L'onglet courant a une couleur différente (orange).
- Liste déroulante (`ListView`) avec image, titre, lieu et prix, récupérés depuis la collection `activities`.
- Un clic sur une activité ouvre son détail.

### US#3 – Détail
- Image, titre, catégorie, lieu, nombre de personnes maximum, prix.
- Bouton **Retour** et bouton **Ajouter au panier** (écriture dans `users/<login>/cart`).

### US#4 – Panier
- Liste des activités du panier (image, titre, lieu, prix) et **total général**.
- Une croix à droite de chaque activité la retire du panier, le total se met à jour.
- Aucun autre bouton (pas de paiement).

### US#5 – Profil
- Login en lecture seule, password obfusqué, anniversaire, adresse, code postal (clavier numérique, chiffres uniquement), ville.
- Bouton **Valider** (dans l'AppBar, comme sur la maquette) qui enregistre en base.
- Bouton **Se déconnecter** qui ramène à la page de login (la pile de navigation est vidée pour ne pas pouvoir revenir en arrière).

### US#6 – Ajout d'une activité (IA)
- Bouton **Ajouter une activité** sur le profil, qui ouvre un formulaire : image, titre, catégorie, lieu, nombre de personnes maximum, prix (clavier numérique, chiffres uniquement), et un bouton **Valider**.
- La **catégorie n'est pas éditable** : elle est remplie automatiquement quand l'image est choisie.
- Pendant l'analyse de l'image, le champ catégorie affiche « Analyse en cours... ». Tant que l'analyse n'est pas terminée, le bouton **Valider** n'enregistre rien (message dans la console), pour ne pas sauvegarder une activité sans vraie catégorie. Même chose si un champ du formulaire est vide.
- Le nombre de personnes maximum et le prix utilisent le clavier numérique et n'acceptent que des chiffres ; ils sont enregistrés comme des **nombres** dans Firestore.

#### Comment fonctionne la partie IA

J'ai utilisé **Google ML Kit – Image Labeling** (package `google_mlkit_image_labeling`). Le modèle tourne directement sur le téléphone : il n'y a pas de clé d'API ni de connexion à un service externe.

ML Kit ne connaît pas nos catégories : il renvoie une liste de « labels » en anglais avec un score de confiance (par exemple `Pizza (0.92)`, `Food (0.88)`). J'ai donc ajouté une étape de correspondance (`category_detector.dart`) :

1. on garde les labels avec une confiance ≥ 0.5 ;
2. on les trie du plus sûr au moins sûr ;
3. pour chaque label, on regarde s'il contient un mot-clé associé à une catégorie (`Sport`, `Shopping`, `Culture`, `Nature`, `Restauration`) ;
4. la première correspondance trouvée donne la catégorie. Si aucune ne correspond, la catégorie vaut `Autre`.

Les labels détectés sont affichés dans la console, ce qui m'a servi à ajuster la liste de mots-clés pendant les tests.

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

Le fichier `lib/firebase_options.dart` doit être généré pour votre projet Firebase :

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Dans la console Firebase, créer une base Firestore (en mode test pour le TP) puis ajouter :
- la collection `users` avec les documents `user1` et `user2` (voir le modèle de données ci-dessus) ;
- la collection `activities` avec quelques activités (le champ `image` contient l'URL d'une image).

Points d'attention lors de la saisie dans la console :
- les noms de champs doivent être écrits exactement comme dans le modèle (`postalCode`, `maxPeople`… en respectant les majuscules) ;
- dans `users`, tous les champs sont de type **string** (y compris `postalCode`, pour garder le `0` de `06000`) ;
- dans `activities`, `maxPeople` et `price` doivent être de type **number** ;
- la sous-collection `cart` n'a pas besoin d'être créée : elle apparaît au premier ajout au panier ;
- en mode test, les règles Firestore expirent au bout de 30 jours : si l'application ne charge plus rien, il faut les prolonger dans l'onglet **Règles**.

### Lancement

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

| Package | Rôle |
|---|---|
| `firebase_core` | initialisation de Firebase |
| `cloud_firestore` | lecture / écriture dans la base Firestore |
| `image_picker` | choix d'une image dans la galerie (US#6) |
| `google_mlkit_image_labeling` | détection des labels de l'image sur le téléphone (US#6) |

---

## 7. Limites connues

- Les mots de passe sont stockés en clair dans Firestore, comme dans le modèle donné par le sujet. Dans une vraie application, on utiliserait Firebase Authentication.
- Le prix est un nombre entier, car le sujet demande que le champ n'accepte que des chiffres.
- La détection de catégorie dépend des labels génériques de ML Kit et d'une liste de mots-clés : une image ambiguë peut tomber dans la mauvaise catégorie ou dans `Autre`. Un modèle entraîné spécifiquement sur nos catégories (par exemple avec Teachable Machine) donnerait de meilleurs résultats.
- L'application a été pensée et testée pour Android uniquement.
- En cas d'échec de connexion, seul un message est affiché dans la console : c'est le minimum demandé par le critère d'acceptance #5 de l'US#1, il n'y a pas de message à l'écran.
- Une même activité ne peut être qu'une seule fois dans le panier : l'ajouter à nouveau ne crée pas de doublon.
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
| US#1 | Connexion avec `user1` / `password1` puis `user2` / `password2` | ✅ redirection vers la liste des activités |
| US#1 | Connexion avec un mauvais mot de passe | ✅ on reste sur la page, `Connexion refusée pour "user1"` dans la console |
| US#2 | Affichage de la liste depuis Firestore (image, titre, lieu, prix) | ✅ |
| US#2 | L'onglet courant est coloré différemment (orange) | ✅ |
| US#3 | Clic sur une activité : image, titre, catégorie, lieu, nombre de personnes max, prix | ✅ |
| US#3 | « Ajouter au panier » | ✅ message « Ajouté au panier », activité visible dans le panier |
| US#3 | « Retour » | ✅ retour à la liste |
| US#4 | Panier avec 2 activités (10 € + 45 €) | ✅ total affiché : 55,00 € |
| US#4 | Suppression d'une activité avec la croix | ✅ l'activité disparaît, total mis à jour (10,00 €) |
| US#4 | Panier de `user2` | ✅ vide : chaque utilisateur a son propre panier |
| US#5 | Affichage du profil de `user1` puis de `user2` | ✅ données correctes, login non modifiable |
| US#5 | Modification de la ville + « Valider », changement d'onglet puis retour | ✅ message « Profil enregistré », la valeur est conservée en base |
| US#5 | « Se déconnecter » | ✅ retour à la page de login |
| US#6 | Bouton « Ajouter une activité » sur le profil | ✅ ouverture du formulaire |
| US#6 | Choix d'une image dans la galerie | ✅ catégorie remplie automatiquement par ML Kit (voir [tableau des images testées](#images-utilisées-pour-tester-lia)) |
