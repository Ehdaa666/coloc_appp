import 'package:cloud_firestore/cloud_firestore.dart';

class ColocationModel {
  final String id;
  final String name;
  final String adminId;
  final List<String> memberIds;
  final String? inviteCode;
  final DateTime createdAt;

  ColocationModel({
    required this.id,
    required this.name,
    required this.adminId,
    this.memberIds = const [],
    this.inviteCode,
    required this.createdAt,
  });

  factory ColocationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ColocationModel(
      id: doc.id,
      name: data['name'] ?? '',
      adminId: data['adminId'] ?? '',
      memberIds: (data['memberIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      inviteCode: data['inviteCode'] as String?,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'adminId': adminId,
      'memberIds': memberIds,
      'inviteCode': inviteCode,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
