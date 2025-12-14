import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/colocation_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Create a colocation and return the model
  Future<ColocationModel> createColocation(
      {required String name, required String adminId}) async {
    final docRef = await _firestore.collection('colocations').add({
      'name': name,
      'adminId': adminId,
      'createdAt': FieldValue.serverTimestamp(),
    });

    final doc = await docRef.get();
    return ColocationModel.fromFirestore(doc);
  }

  /// Get a single colocation by id
  Future<ColocationModel?> getColocation(String colocationId) async {
    final doc =
        await _firestore.collection('colocations').doc(colocationId).get();
    if (!doc.exists) return null;
    return ColocationModel.fromFirestore(doc);
  }

  /// Stream a colocation document
  Stream<ColocationModel?> colocationStream(String colocationId) {
    return _firestore
        .collection('colocations')
        .doc(colocationId)
        .snapshots()
        .map((snap) {
      if (!snap.exists) return null;
      return ColocationModel.fromFirestore(snap);
    });
  }

  /// Get members by list of user ids
  Future<List<UserModel>> getColocationMembers(List<String> memberIds) async {
    if (memberIds.isEmpty) return [];
    final users = <UserModel>[];
    // Firestore doesn't support IN queries with more than 10 elements on some plans,
    // so query in chunks when necessary.
    const chunkSize = 10;
    for (var i = 0; i < memberIds.length; i += chunkSize) {
      final chunk = memberIds.sublist(i,
          i + chunkSize > memberIds.length ? memberIds.length : i + chunkSize);
      final snap = await _firestore
          .collection('users')
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      users.addAll(snap.docs.map((d) => UserModel.fromFirestore(d)));
    }
    return users;
  }

  /// Join a colocation using an invite code
  Future<ColocationModel?> joinColocation(
      {required String inviteCode, required String userId}) async {
    // Find colocation by inviteCode field
    final query = await _firestore
        .collection('colocations')
        .where('inviteCode', isEqualTo: inviteCode)
        .limit(1)
        .get();

    if (query.docs.isEmpty) return null;

    final colDoc = query.docs.first;
    final colocationId = colDoc.id;

    final batch = _firestore.batch();
    final userRef = _firestore.collection('users').doc(userId);
    batch.update(userRef, {'currentColocationId': colocationId});

    final memberRef = _firestore
        .collection('colocations')
        .doc(colocationId)
        .collection('members')
        .doc(userId);
    batch.set(memberRef, {'joinedAt': FieldValue.serverTimestamp()});

    await batch.commit();

    final updated =
        await _firestore.collection('colocations').doc(colocationId).get();
    return ColocationModel.fromFirestore(updated);
  }

  /// Join a colocation using invite code and return the colocation ID
  Future<String?> joinColocationByCode(String code, String userId) async {
    try {
      // Find colocation by inviteCode
      final query = await _firestore
          .collection('colocations')
          .where('inviteCode', isEqualTo: code)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        return null; // Code not found
      }

      final colocationId = query.docs.first.id;

      // Add user to colocation members
      final batch = _firestore.batch();

      // Update user document
      final userRef = _firestore.collection('users').doc(userId);
      batch.update(userRef, {'currentColocationId': colocationId});

      // Add member to colocation's members subcollection
      final memberRef = _firestore
          .collection('colocations')
          .doc(colocationId)
          .collection('members')
          .doc(userId);
      batch.set(memberRef, {'joinedAt': FieldValue.serverTimestamp()});

      // Add user to members array in colocation document
      final colocationRef =
          _firestore.collection('colocations').doc(colocationId);
      batch.update(colocationRef, {
        'members': FieldValue.arrayUnion([userId]),
      });

      await batch.commit();

      return colocationId;
    } catch (e) {
      rethrow;
    }
  }

  /// Remove a member from a colocation (admin only check should be performed by caller)
  Future<void> removeMember(
      {required String colocationId,
      required String memberId,
      required String adminId}) async {
    final batch = _firestore.batch();

    final memberRef = _firestore
        .collection('colocations')
        .doc(colocationId)
        .collection('members')
        .doc(memberId);
    batch.delete(memberRef);

    final userRef = _firestore.collection('users').doc(memberId);
    batch.update(userRef, {'currentColocationId': FieldValue.delete()});

    // Remove from members array
    final colocationRef =
        _firestore.collection('colocations').doc(colocationId);
    batch.update(colocationRef, {
      'members': FieldValue.arrayRemove([memberId]),
    });

    await batch.commit();
  }

  /// Update colocation fields
  Future<void> updateColocation(
      {required String colocationId,
      String? name,
      Map<String, dynamic>? rules}) async {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (rules != null) data['rules'] = rules;
    if (data.isEmpty) return;
    await _firestore.collection('colocations').doc(colocationId).update(data);
  }

  /// Remove a user from a colocation
  Future<void> leaveColocation(
      {required String colocationId, required String userId}) async {
    final batch = _firestore.batch();

    // Remove reference from user document
    final userRef = _firestore.collection('users').doc(userId);
    batch.update(userRef, {'currentColocationId': FieldValue.delete()});

    // Remove membership in colocation members subcollection
    final memberRef = _firestore
        .collection('colocations')
        .doc(colocationId)
        .collection('members')
        .doc(userId);
    batch.delete(memberRef);

    // Remove from members array
    final colocationRef =
        _firestore.collection('colocations').doc(colocationId);
    batch.update(colocationRef, {
      'members': FieldValue.arrayRemove([userId]),
    });

    await batch.commit();
  }
}
