# 🪵 Nador Westwood — Application Mobile

> Application mobile e-commerce B2B pour **Nador West Wood**, spécialiste du bois d'ingénierie et de la menuiserie industrielle (Nador, Maroc).

**Version** : 1.0.0  
**Framework** : Flutter 3.x (Dart SDK ^3.9.0)  
**Backend** : Laravel (API REST) — `https://nadorwestwood.com/api`  
**Éditeur** : Artgon MEDIA

---

## 📑 Table des Matières

1. [Fonctionnalités](#-fonctionnalités)
2. [Architecture](#-architecture)
3. [Stack Technologique](#-stack-technologique)
4. [Arborescence du Projet](#-arborescence-du-projet)
5. [Modèle de Données](#-modèle-de-données)
6. [Navigation & Routes](#-navigation--routes)
7. [Gestion d'État (BLoC)](#-gestion-détat-bloc)
8. [Réseau & API](#-réseau--api)
9. [Synchronisation Offline-First](#-synchronisation-offline-first)
10. [Authentification](#-authentification)
11. [Services Firebase](#-services-firebase)
12. [Thème & Design System](#-thème--design-system)
13. [Internationalisation (i18n)](#-internationalisation-i18n)
14. [Installation & Lancement](#-installation--lancement)
15. [Build & Déploiement](#-build--déploiement)

---

## ✨ Fonctionnalités

| Module | Détail |
|---|---|
| **Catalogue Produits** | Navigation par catégories (Panneau Particule Mélaminé, MDF Mélaminé, MDF Hydrofuge), filtrage, recherche autocomplete |
| **Fiche Produit** | Galerie d'images, configurations (épaisseur, dimensions), avis clients, documents PDF |
| **Panier & Checkout** | Ajout au panier avec configurations, gestion des quantités, passage de commande |
| **Système de Devis (B2B)** | Panier devis séparé, demande de devis multi-produits, export PDF |
| **Wishlist** | Ajout/retrait de favoris avec synchronisation serveur |
| **Commandes** | Historique, détail, annulation, téléchargement PDF |
| **Profil** | Gestion du profil, adresses de livraison (CRUD) |
| **Notifications Push** | Firebase Cloud Messaging, badge de compteur non-lu |
| **Scanner QR/Barcode** | Scan de code produit via caméra |
| **Blog / Actualités** | Liste d'articles, détail avec rendu HTML |
| **Authentification** | Email/mot de passe, Google Sign-In, Facebook Login |
| **Onboarding** | Écran de bienvenue au premier lancement |
| **Multi-langue** | Français, Arabe, Anglais |
| **Mode Offline** | Cache local Hive, queue de synchronisation |

---

## 🏗 Architecture

Le projet suit une **Clean Architecture** adaptée à Flutter, découpée en 4 couches :

```
lib/
├── core/            ← Couche transversale (réseau, auth, sync, thème, utils)
├── data/            ← Implémentation des données (models, datasources, repos)
├── domain/          ← Logique métier pure (entities, interfaces, usecases)
├── features/        ← Modules fonctionnels autonomes (auth feature)
└── presentation/    ← UI (screens, widgets, blocs)
```

### Flux de données

```
UI (Screen) → BLoC → Repository (interface) → RepositoryImpl → DataSource (API / Local)
                                                                     ↕
                                                              SyncManager (offline queue)
```

---

## 🔧 Stack Technologique

| Catégorie | Package | Rôle |
|---|---|---|
| **State Management** | `flutter_bloc` | Pattern BLoC/Cubit |
| **Navigation** | `go_router` | Routage déclaratif avec guards |
| **HTTP Client** | `dio` | Client HTTP avec interceptors |
| **Cache Local** | `hive` + `hive_flutter` | Base NoSQL locale pour le mode offline |
| **Stockage Sécurisé** | `flutter_secure_storage` | Tokens JWT (Android Keystore / iOS Keychain) |
| **Firebase** | `firebase_core`, `firebase_messaging`, `firebase_analytics`, `firebase_crashlytics` | Push, Analytics, Crash reporting |
| **Auth Sociale** | `google_sign_in`, `flutter_facebook_auth` | OAuth social |
| **Images** | `cached_network_image` | Cache réseau d'images |
| **PDF** | `pdf`, `printing` | Génération et impression de factures |
| **Scanner** | `mobile_scanner` | Lecture QR/barcode via caméra |
| **Animations** | `lottie`, `shimmer` | Animations Lottie et effets shimmer loading |
| **UI** | `google_fonts`, `smooth_page_indicator` | Typographie et indicateurs |
| **Connectivité** | `connectivity_plus` | Détection du statut réseau |
| **Sécurité** | `crypto` | SHA-256 pour SSL certificate pinning |
| **Sérialisation** | `json_annotation` + `json_serializable` | Génération de code JSON |
| **Fonctionnel** | `fpdart`, `equatable` | Programmation fonctionnelle, comparaison d'objets |
| **Tests** | `bloc_test`, `mocktail` | Tests unitaires BLoC |

---

## 📂 Arborescence du Projet

```
lib/
├── main.dart                          ← Point d'entrée, DI, routing
│
├── core/
│   ├── auth/
│   │   ├── auth_guard.dart            ← Guard GoRouter (redirection si non-authentifié)
│   │   └── token_manager.dart         ← Gestion access/refresh tokens + expiry
│   ├── constants/
│   │   ├── api_constants.dart         ← Tous les endpoints API centralisés
│   │   └── app_constants.dart         ← Clés de stockage, version app
│   ├── errors/                        ← Classes d'erreurs/exceptions custom
│   ├── local/
│   │   └── hive_service.dart          ← Gestion des boxes Hive (cache offline)
│   ├── navigation/                    ← Utilitaires de navigation
│   ├── network/
│   │   ├── dio_client.dart            ← Client Dio singleton (SSL pinning, interceptors)
│   │   ├── api_response.dart          ← Wrapper de réponse API générique
│   │   ├── base_repository.dart       ← Repository de base avec gestion d'erreurs
│   │   ├── network_info.dart          ← Détection connectivité (online/offline)
│   │   └── interceptors/
│   │       ├── auth_interceptor.dart  ← Injection Bearer token + refresh automatique
│   │       ├── retry_interceptor.dart ← Retry automatique (3 tentatives, backoff)
│   │       └── cache_interceptor.dart ← Cache HTTP des réponses GET
│   ├── notifications/                 ← Configuration FCM
│   ├── realtime/                      ← (Préparé pour WebSocket)
│   ├── services/
│   │   ├── notification_service.dart  ← Service FCM complet
│   │   ├── pdf_invoice_service.dart   ← Génération PDF factures
│   │   └── ai_quote_service.dart      ← Service devis intelligent
│   ├── sync/
│   │   ├── sync_manager.dart          ← Orchestrateur de sync offline → online
│   │   └── sync_queue.dart            ← File d'attente FIFO persistante (Hive)
│   ├── theme/
│   │   ├── app_theme.dart             ← Thèmes Light/Dark Material 3
│   │   ├── app_colors.dart            ← Palette de couleurs
│   │   ├── app_text_styles.dart       ← Styles typographiques
│   │   ├── app_spacing.dart           ← Système d'espacement
│   │   ├── app_shadows.dart           ← Ombres et élévations
│   │   └── wood_textures.dart         ← Textures bois custom
│   └── utils/                         ← Helpers, formatters, extensions
│
├── data/
│   ├── models/                        ← Modèles JSON (sérialisation/désérialisation)
│   │   ├── product_model.dart
│   │   ├── category_model.dart
│   │   ├── cart_item_model.dart
│   │   ├── order_model.dart
│   │   ├── user_model.dart
│   │   ├── news_model.dart
│   │   ├── banner_model.dart
│   │   ├── address_model.dart
│   │   ├── devis_options.dart
│   │   ├── login_request_model.dart
│   │   └── login_response_model.dart
│   ├── datasources/                   ← Sources de données (API + Local)
│   │   ├── product_api_service.dart
│   │   ├── product_local_data_source.dart
│   │   ├── auth_api_service.dart
│   │   ├── cart_api_service.dart
│   │   ├── order_api_service.dart
│   │   ├── news_api_service.dart
│   │   ├── devis_service.dart
│   │   └── social_auth_service.dart
│   └── repositories/                  ← Implémentation des contrats du domaine
│       ├── product_repository_impl.dart
│       ├── auth_repository_impl.dart
│       ├── cart_repository_impl.dart
│       ├── order_repository_impl.dart
│       └── news_repository_impl.dart
│
├── domain/
│   ├── entities/                      ← Objets métier purs (sans dépendance framework)
│   │   ├── product_entity.dart
│   │   ├── category_entity.dart
│   │   ├── cart_item_entity.dart
│   │   ├── order_entity.dart
│   │   ├── user_entity.dart
│   │   ├── news_entity.dart
│   │   ├── banner_entity.dart
│   │   └── address_entity.dart
│   ├── repositories/                  ← Contrats/interfaces abstraites
│   │   ├── product_repository.dart
│   │   ├── auth_repository.dart
│   │   ├── cart_repository.dart
│   │   ├── order_repository.dart
│   │   └── news_repository.dart
│   └── usecases/                      ← Cas d'usage métier
│
├── features/
│   └── auth/presentation/             ← Feature auth isolée
│
├── presentation/
│   ├── blocs/                         ← State management (7 BLoCs)
│   │   ├── auth/       (AuthBloc)
│   │   ├── home/       (HomeBloc)
│   │   ├── product/    (ProductBloc, ReviewBloc)
│   │   ├── cart/       (CartBloc)
│   │   ├── order/      (OrderBloc)
│   │   ├── news/       (NewsBloc)
│   │   └── language/   (LanguageBloc)
│   ├── screens/                       ← 21 écrans
│   └── widgets/                       ← 12 widgets réutilisables
│
└── l10n/                              ← Fichiers de traduction ARB
```

---

## 📊 Modèle de Données

| Entité | Champs principaux | Source |
|---|---|---|
| `Product` | id, name, slug, price, images, category, variants, documents | API |
| `Category` | id, name, slug, image, parentId | API |
| `CartItem` | id, productId, quantity, price, configurations (épaisseur, dimensions) | API |
| `Order` | id, status, total, items, shippingAddress, dates | API |
| `User` | id, name, email, phone, avatar | API + SecureStorage |
| `News` | id, title, content (HTML), image, date, author | API |
| `Banner` | id, title, image, link | API |
| `Address` | id, label, line1, line2, city, zipCode, country, isDefault | API |

---

## 🧭 Navigation & Routes

Le routage utilise **GoRouter** avec un `AuthGuard` qui redirige vers `/login` si le token est absent ou expiré.

| Route | Écran | Auth requise |
|---|---|---|
| `/` | SplashScreen | Non |
| `/onboarding` | OnboardingScreen | Non |
| `/login` | LoginScreen | Non |
| `/register` | RegisterScreen | Non |
| `/home` | HomeScreen | Oui |
| `/catalog` | CatalogScreen | Oui |
| `/search` | SearchScreen | Oui |
| `/product/:id` | ProductDetailScreen | Oui |
| `/cart` | CartScreen | Oui |
| `/checkout` | CheckoutScreen | Oui |
| `/wishlist` | WishlistScreen | Oui |
| `/profile` | ProfileScreen | Oui |
| `/orders` | OrdersScreen | Oui |
| `/orders/:id` | OrderDetailScreen | Oui |
| `/notifications` | NotificationsScreen | Oui |
| `/scanner` | ScannerScreen | Oui |
| `/news` | NewsListScreen | Oui |
| `/news/:id` | NewsDetailScreen | Oui |
| `/addresses` | AddressListScreen | Oui |
| `/addresses/add` | AddEditAddressScreen | Oui |

En cas de réponse **401** de l'API, l'`AuthInterceptor` déclenche automatiquement une redirection vers `/login`.

---

## 🧠 Gestion d'État (BLoC)

7 BLoCs gèrent l'état applicatif global via `MultiBlocProvider` :

| BLoC | Responsabilité | Événements clés |
|---|---|---|
| `AuthBloc` | Authentification, session | `AuthCheckRequested`, `LoginSubmitted`, `LogoutRequested` |
| `HomeBloc` | Données page d'accueil (bannières, catégories, produits vedettes) | `HomeFetchDataRequested` |
| `ProductBloc` | Catalogue, détail produit, recherche | `ProductFetchRequested`, `ProductSearchRequested` |
| `CartBloc` | Panier (ajout, suppression, mise à jour quantité) | `CartFetchRequested`, `CartItemAdded`, `CartItemRemoved` |
| `OrderBloc` | Commandes (création, historique, annulation) | `OrdersFetchRequested`, `OrderPlaced`, `OrderCancelled` |
| `NewsBloc` | Articles de blog | `NewsFetchRequested` |
| `LanguageBloc` | Changement de langue (FR/AR/EN) | `LoadSavedLanguage`, `ChangeLanguage` |
| `ReviewBloc` | Avis produits | Gestion des reviews |

---

## 🌐 Réseau & API

### Client HTTP (Dio)

Le `DioClient` est un singleton configuré avec :

- **Base URL** : `https://nadorwestwood.com/api/v1`
- **SSL Certificate Pinning** : Vérification SHA-256 du certificat serveur
- **Timeouts** : Connect 10s, Receive 30s, Send 30s
- **Headers automatiques** : `Accept`, `Content-Type`, `X-App-Version`, `X-Platform`

### Interceptors (chaîne)

```
Request → AuthInterceptor → RetryInterceptor → CacheInterceptor → [LogInterceptor debug] → Serveur
```

1. **AuthInterceptor** : Injecte le `Bearer token` dans chaque requête. Gère le refresh token automatique sur 401.
2. **RetryInterceptor** : Retry jusqu'à 3 fois sur erreurs réseau/5xx avec backoff exponentiel.
3. **CacheInterceptor** : Cache les réponses GET pour le mode offline.

### Endpoints API

Les endpoints sont centralisés dans `ApiConstants` et couvrent :

- **Auth** : `/client/auth/login`, `/client/auth/register`, `/client/auth/social-login`
- **Produits** : `/products`, `/products/featured`, `/products/:id`
- **Recherche** : `/search`, `/search/autocomplete`
- **Panier** : `/cart`, `/cart/items`, `/cart/clear`
- **Commandes** : `/orders`, `/orders/:id`, `/orders/:id/cancel`
- **Devis** : `/client/quote-cart/*`, `/client/quotes/*`
- **Wishlist** : `/wishlist`, `/wishlist/toggle`
- **News** : `/news`, `/news/:id`
- **Notifications** : `/notifications`
- **Profil** : `/profile`, `/addresses`

---

## 🔄 Synchronisation Offline-First

L'application implémente un mécanisme de **sync queue** pour les opérations effectuées hors-ligne.

### Principe de fonctionnement

1. Quand l'utilisateur est **offline**, les opérations d'écriture (ajout panier, passage de commande, etc.) sont sérialisées en `SyncOperation` et enfilées dans une **queue FIFO persistée dans Hive**.
2. Le `SyncManager` écoute les changements de connectivité (`connectivity_plus`).
3. Dès que le réseau revient (WiFi, Mobile, Ethernet), la queue est **rejouée** dans l'ordre chronologique.

### Gestion des erreurs de sync

| Code HTTP | Comportement |
|---|---|
| **2xx** | Succès → opération retirée de la queue |
| **409 (Conflict)** | Conflit serveur → opération abandonnée (le serveur fait autorité) |
| **400, 404, 422** | Erreur client irrécupérable → opération abandonnée |
| **5xx / Réseau** | Retry avec backoff exponentiel (`2s × retryCount`), max 5 tentatives |

### Données de la SyncOperation

```dart
{
  "id": "uuid-unique",
  "endpoint": "/cart/items",
  "method": "POST",
  "body": { ... },
  "timestamp": 1714000000000,
  "retry_count": 0
}
```

- Les opérations **expirent après 24 heures** (nettoyage automatique).
- Le cache de lecture (produits) est géré séparément par `ProductLocalDataSource` via Hive.

---

## 🔐 Authentification

### Flux d'authentification

```
                    ┌──────────────┐
                    │ SplashScreen │
                    └──────┬───────┘
                           │ AuthGuard vérifie le token
                    ┌──────┴───────┐
              Token valide?         Token absent/expiré?
                    │                       │
             ┌──────┴──────┐         ┌──────┴──────┐
             │   /home     │         │   /login    │
             └─────────────┘         └─────────────┘
```

### Méthodes supportées

| Méthode | Implémentation |
|---|---|
| Email + Mot de passe | `AuthApiService` → Laravel Sanctum |
| Google Sign-In | `google_sign_in` → `/client/auth/social-login` |
| Facebook Login | `flutter_facebook_auth` → `/client/auth/social-login` |

### Stockage des tokens

- **Access Token** : `FlutterSecureStorage` (Keychain iOS / Keystore Android)
- **Refresh Token** : `FlutterSecureStorage`
- **Expiration** : Stockée en ISO 8601, vérifiée par `TokenManager.isTokenExpired()`
- **Refresh automatique** : L'`AuthInterceptor` détecte les 401 et tente un refresh transparent

---

## 🔥 Services Firebase

| Service | Usage |
|---|---|
| **Firebase Core** | Initialisation |
| **Firebase Messaging (FCM)** | Notifications push (foreground + background + cold start) |
| **Firebase Analytics** | Suivi des événements utilisateur |
| **Firebase Crashlytics** | Rapports de crash automatiques (`FlutterError.onError`) |

---

## 🎨 Thème & Design System

Le design system est défini dans `core/theme/` :

| Fichier | Contenu |
|---|---|
| `app_theme.dart` | Thèmes `lightTheme` / `darkTheme` Material 3 |
| `app_colors.dart` | Palette de couleurs (primaire bois, accents, neutres) |
| `app_text_styles.dart` | Styles typographiques |
| `app_typography.dart` | Système typo complet (Google Fonts) |
| `app_spacing.dart` | Constantes d'espacement (padding, margin, gaps) |
| `app_shadows.dart` | Ombres et élévations |
| `wood_textures.dart` | Textures et gradients thème bois |

### Widgets réutilisables (12)

`ProductCard`, `PrimaryButton`, `CustomTextField`, `PriceWidget`, `RatingWidget`, `BadgeWidget`, `EmptyStateWidget`, `LoadingShimmer`, `OrderStatusChip`, `OtpField`, `ProgressSteps`, `WishlistHeartButton`

---

## 🌍 Internationalisation (i18n)

- Système : Flutter ARB (`flutter_localizations` + `intl`)
- Fichiers : `lib/l10n/*.arb`
- Configuration : `l10n.yaml`
- Langues : **Français** (défaut), **Arabe**, **Anglais**
- Gestion runtime : `LanguageBloc` avec persistance dans `SharedPreferences`

---

## 🚀 Installation & Lancement

### Prérequis

- Flutter SDK ≥ 3.9.0
- Dart SDK ≥ 3.9.0
- Android Studio / Xcode
- Fichier `google-services.json` (Android) et `GoogleService-Info.plist` (iOS) pour Firebase

### Installation

```bash
# Cloner et installer les dépendances
cd nador_mobile
flutter pub get

# Générer le code (JSON serializable, Hive adapters)
dart run build_runner build --delete-conflicting-outputs

# Lancer en mode debug
flutter run
```

### Variables d'environnement (build-time)

```bash
# Changer l'URL de l'API (défaut : https://nadorwestwood.com/api)
flutter run --dart-define=API_ROOT=https://staging.nadorwestwood.com/api

# Activer le SSL Pinning
flutter run --dart-define=SSL_FINGERPRINT=abc123...
```

---

## 📦 Build & Déploiement

### APK Release (Android)

```bash
flutter clean
flutter pub get
flutter build apk --release
```

> L'APK signé sera dans : `build/app/outputs/flutter-apk/app-release.apk`

Le keystore de signature est situé dans le dossier parent : `../nadorwestwood-release.jks`

### Script automatisé

Un script PowerShell `deploy.ps1` (dossier parent) automatise :
1. La préparation de l'archive Hostinger (backend Laravel modifié)
2. La compilation de l'APK Flutter en mode release

```powershell
cd "C:\Users\LENOVO\Desktop\nador west wood\mobile"
.\deploy.ps1
```

### Icône de l'application

```bash
dart run flutter_launcher_icons
```

Configuration dans `pubspec.yaml` → section `flutter_icons`.

---

> **© 2026 Artgon MEDIA** — Développé pour Nador West Wood
