# 🏠 Coloc'App - Application de Gestion de Colocation

Application mobile Flutter pour faciliter la gestion quotidienne d'une colocation.

## 📋 Fonctionnalités

- ✅ Authentification (Email/Password)
- ✅ Création et gestion de colocation
- ✅ Gestion des tâches ménagères
- ✅ Suivi des dépenses et balance des comptes
- ✅ Partage de documents
- ✅ Messagerie interne
- ✅ Mode sombre/clair
- ✅ Multi-plateforme (Android, iOS, Web)

## 🚀 Installation

### Prérequis

- Flutter SDK (>= 3.0.0)
- Dart SDK (>= 3.0.0)
- Firebase CLI
- Android Studio / Xcode (pour émulateurs)
- Un compte Firebase

### Étapes d'installation

1. **Cloner le projet**
```bash
git clone 
cd coloc_app
```

2. **Installer les dépendances**
```bash
flutter pub get
```

3. **Configurer Firebase**

a. Créer un projet Firebase sur [console.firebase.google.com](https://console.firebase.google.com)

b. Activer les services :
   - Authentication (Email/Password)
   - Cloud Firestore
   - Storage
   - (Optionnel) Cloud Messaging

c. Installer FlutterFire CLI :
```bash
dart pub global activate flutterfire_cli
```

d. Configurer Firebase dans votre projet :
```bash
flutterfire configure
```

4. **Configurer les règles de sécurité**

a. Dans Firebase Console → Firestore Database → Règles
   - Copier le contenu du fichier `firestore.rules`

b. Dans Firebase Console → Storage → Règles
   - Copier le contenu du fichier `storage.rules`

5. **Lancer l'application**

Pour Android :
```bash
flutter run
```

Pour Web :
```bash
flutter run -d chrome
```

Pour iOS :
```bash
flutter run -d ios
```

## 📁 Structure du Projet

```
lib/
├── main.dart                 # Point d'entrée
├── firebase_options.dart     # Config Firebase
├── core/
│   ├── constants/           # Constantes (couleurs, strings)
│   ├── theme/              # Thèmes de l'app
│   └── utils/              # Utilitaires (validators)
├── models/                  # Modèles de données
├── services/               # Services (Firebase, API)
├── providers/              # State management (Provider)
├── views/                  # Écrans de l'application
└── widgets/                # Widgets réutilisables
```

## 🎨 Architecture

- **Pattern**: Clean Architecture avec Provider
- **State Management**: Provider
- **Database**: Cloud Firestore
- **Storage**: Firebase Storage
- **Authentication**: Firebase Auth

## 🔑 Fonctionnalités par Rôle

### Utilisateur
- Voir et ajouter des tâches
- Ajouter des dépenses
- Voir la balance des comptes
- Partager des documents
- Discuter dans le chat
- Quitter la colocation

### Admin (Référent)
- Toutes les fonctionnalités utilisateur
- Créer une colocation
- Gérer les membres (supprimer)
- Valider les dépenses importantes

## 🧪 Tests

Pour exécuter les tests :
```bash
flutter test
```

## 📦 Build

### Android APK
```bash
flutter build apk --release
```

### Android App Bundle
```bash
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## 🔐 Sécurité

- Authentification Firebase
- Règles de sécurité Firestore
- Règles de sécurité Storage
- Validation côté client et serveur

## 📝 Variables d'environnement

Le fichier `firebase_options.dart` est généré automatiquement par FlutterFire CLI.
Ne partagez JAMAIS ce fichier publiquement !

## 🐛 Debugging

Activer les logs Firebase :
```dart
FirebaseFirestore.instance.settings = const Settings(
  persistenceEnabled: true,
  cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
);
```

## 📱 Plateformes Supportées

- ✅ Android (API 21+)
- ✅ iOS (12.0+)
- ✅ Web (Chrome, Firefox, Safari)

## 🤝 Contribution

1. Fork le projet
2. Créer une branche (`git checkout -b feature/AmazingFeature`)
3. Commit les changements (`git commit -m 'Add AmazingFeature'`)
4. Push vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrir une Pull Request

## 📄 Licence

Ce projet est sous licence MIT.

## 👥 Auteurs

- Ehdaa Maayoufa

## 🙏 Remerciements

- Flutter Team
- Firebase Team
- La communauté Flutter

## 📞 Support

Pour toute question ou problème :
- Email: maaehdaa@gmail.com
- Issues: [GitHub Issues](https://github.com/votre-repo/issues)

## 🔄 Changelog

### Version 1.0.0 (Date)
- 🎉 Version initiale
- ✨ Authentification
- ✨ Gestion de colocation
- ✨ Tâches
- ✨ Dépenses
- ✨ Documents
- ✨ Chat
- ✨ Mode sombre

---

Made with ❤️ using Flutter"# coloc_app" 
"# Colocat_App" 
