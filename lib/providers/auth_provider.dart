import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String? photoURL;
  final String? colocationId;

  UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoURL,
    this.colocationId,
  });

  /// Getter pour accéder au nom (alias pour displayName)
  String get name => displayName;
}

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _user;
  UserModel? _currentUser;
  bool _isLoading = true; // CHANGED: Start with true
  String? _errorMessage;

  User? get user => _user;
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  String? get errorMessage => _errorMessage;

  /// Initialise l'authentification et écoute les changements
  void init() {
    _isLoading = true; // ADDED: Set loading to true at start
    notifyListeners(); // ADDED: Notify listeners

    _auth.authStateChanges().listen((User? user) async {
      _user = user;
      if (user != null) {
        await _loadUserData(user.uid);
      } else {
        _currentUser = null;
      }
      _isLoading = false; // ADDED: Set loading to false after check
      notifyListeners();
    });
  }

  /// Charge les données utilisateur depuis Firestore
  Future<void> _loadUserData(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        final data = doc.data()!;
        _currentUser = UserModel(
          id: userId,
          email: _user?.email ?? data['email'] ?? '',
          displayName:
              data['displayName'] ?? _user?.displayName ?? 'Utilisateur',
          photoURL: data['photoURL'],
          colocationId: data['currentColocationId'],
        );
      } else {
        _currentUser = UserModel(
          id: userId,
          email: _user?.email ?? '',
          displayName: _user?.displayName ?? 'Utilisateur',
          photoURL: _user?.photoURL,
        );
      }
    } catch (e) {
      _currentUser = UserModel(
        id: userId,
        email: _user?.email ?? '',
        displayName: _user?.displayName ?? 'Utilisateur',
        photoURL: _user?.photoURL,
      );
    }
    // Note: notifyListeners() is called in init() after this completes
  }

  /// Connexion avec email et mot de passe
  Future<bool> signIn({required String email, required String password}) async {
    return login(email, password);
  }

  /// Connexion avec email et mot de passe (méthode principale)
  Future<bool> login(String email, String password) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _handleAuthError(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Inscription avec email, mot de passe et nom complet
  Future<bool> signUp({
    required String email,
    required String password,
    String? name,
    String? fullName,
  }) async {
    final displayName = fullName ?? name ?? 'Utilisateur';
    return register(email, password, displayName);
  }

  /// Inscription avec email et mot de passe (méthode principale)
  Future<bool> register(String email, String password, String fullName) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Créer le profil utilisateur dans Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'userId': userCredential.user!.uid,
        'email': email,
        'displayName': fullName,
        'photoURL': null,
        'phoneNumber': null,
        'createdAt': FieldValue.serverTimestamp(),
        'currentColocationId': null,
        'notifications': {
          'tasks': true,
          'expenses': true,
          'messages': true,
          'events': true,
        },
        'preferences': {
          'theme': 'light',
          'language': 'fr',
        },
      });

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _handleAuthError(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Mettre à jour l'ID de colocation de l'utilisateur
  Future<bool> updateColocationId(String colocationId) async {
    try {
      if (_user == null) return false;

      await _firestore.collection('users').doc(_user!.uid).update({
        'currentColocationId': colocationId,
      });

      // Mettre à jour le currentUser local
      if (_currentUser != null) {
        _currentUser = UserModel(
          id: _currentUser!.id,
          email: _currentUser!.email,
          displayName: _currentUser!.displayName,
          photoURL: _currentUser!.photoURL,
          colocationId: colocationId,
        );
      }

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur lors de la mise à jour de la colocation';
      notifyListeners();
      return false;
    }
  }

  /// Déconnexion (alias)
  Future<void> signOut() async {
    return logout();
  }

  /// Déconnexion (méthode principale)
  Future<void> logout() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _auth.signOut();

      _user = null;
      _currentUser = null;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur de déconnexion';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Réinitialiser le mot de passe
  Future<bool> resetPassword(String email) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _auth.sendPasswordResetEmail(email: email);

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _handleAuthError(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Gérer les erreurs d'authentification Firebase
  String _handleAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Utilisateur non trouvé';
      case 'wrong-password':
        return 'Mot de passe incorrect';
      case 'email-already-in-use':
        return 'Cet email est déjà utilisé';
      case 'weak-password':
        return 'Le mot de passe est trop faible';
      case 'invalid-email':
        return 'Email invalide';
      case 'operation-not-allowed':
        return 'Opération non autorisée';
      case 'too-many-requests':
        return 'Trop de tentatives. Réessayez plus tard';
      default:
        return 'Une erreur est survenue: $code';
    }
  }
}
