import 'package:flutter/material.dart';
import '../models/colocation_model.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';

class ColocationProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  ColocationModel? _currentColocation;
  List<UserModel> _members = [];
  bool _isLoading = false;
  String? _errorMessage;

  ColocationModel? get currentColocation => _currentColocation;
  List<UserModel> get members => _members;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Charger la colocation actuelle
  Future<void> loadColocation(String colocationId) async {
    try {
      _isLoading = true;
      notifyListeners();

      _currentColocation = await _firestoreService.getColocation(colocationId);

      if (_currentColocation != null) {
        await loadMembers(_currentColocation!.memberIds);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Charger les membres
  Future<void> loadMembers(List<String> memberIds) async {
    if (memberIds.isEmpty) {
      _members = [];
      notifyListeners();
      return;
    }

    try {
      _isLoading = true;
      notifyListeners();

      final members = await _firestoreService.getColocationMembers(memberIds);
      _members = members;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Stream de la colocation
  Stream<ColocationModel?> colocationStream(String colocationId) {
    return _firestoreService.colocationStream(colocationId);
  }

  // Créer une colocation
  Future<ColocationModel?> createColocation({
    required String name,
    required String adminId,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final colocation = await _firestoreService.createColocation(
        name: name,
        adminId: adminId,
      );

      _currentColocation = colocation;
      _isLoading = false;
      notifyListeners();

      return colocation;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // Rejoindre une colocation
  Future<ColocationModel?> joinColocation({
    required String inviteCode,
    required String userId,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final colocation = await _firestoreService.joinColocation(
        inviteCode: inviteCode,
        userId: userId,
      );

      _currentColocation = colocation;
      _isLoading = false;
      notifyListeners();

      return colocation;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // Quitter la colocation
  Future<bool> leaveColocation({
    required String colocationId,
    required String userId,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.leaveColocation(
        colocationId: colocationId,
        userId: userId,
      );

      _currentColocation = null;
      _members = [];
      _isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Supprimer un membre (admin seulement)
  Future<bool> removeMember({
    required String colocationId,
    required String memberId,
    required String adminId,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.removeMember(
        colocationId: colocationId,
        memberId: memberId,
        adminId: adminId,
      );

      // Recharger les membres
      if (_currentColocation != null) {
        await loadColocation(colocationId);
      }

      _isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Mettre à jour la colocation
  Future<bool> updateColocation({
    required String colocationId,
    String? name,
    Map<String, dynamic>? rules,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.updateColocation(
        colocationId: colocationId,
        name: name,
        rules: rules,
      );

      // Recharger la colocation
      await loadColocation(colocationId);

      _isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Effacer les erreurs
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Reset
  void reset() {
    _currentColocation = null;
    _members = [];
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
