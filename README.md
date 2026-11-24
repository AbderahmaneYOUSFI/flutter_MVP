# MIAGED – TP2 Développement Mobile (MIAGE IA2)

Application Flutter permettant de s'inscrire à des activités : consulter la liste des activités, voir leur détail, les ajouter à un panier, gérer son profil et ajouter une nouvelle activité dont la catégorie est détectée automatiquement par une IA à partir de l'image.

Les données sont stockées dans **Firebase Cloud Firestore**.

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

| Image | Catégorie obtenue |
|---|---|
| _à compléter_ | |

---

## 6. Installation et lancement

### Prérequis
- Flutter (testé avec Flutter 3.47 / Dart 3.13)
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

### Lancement

```bash
flutter pub get
flutter run
```

---

## 7. Limites connues

- Les mots de passe sont stockés en clair dans Firestore, comme dans le modèle donné par le sujet. Dans une vraie application, on utiliserait Firebase Authentication.
- Le prix est un nombre entier, car le sujet demande que le champ n'accepte que des chiffres.
- La détection de catégorie dépend des labels génériques de ML Kit et d'une liste de mots-clés : une image ambiguë peut tomber dans la mauvaise catégorie ou dans `Autre`. Un modèle entraîné spécifiquement sur nos catégories (par exemple avec Teachable Machine) donnerait de meilleurs résultats.
- L'application a été pensée et testée pour Android uniquement.
