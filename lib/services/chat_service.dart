import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<MessageModel>> getConversation(String colocationId) {
    return _firestore
        .collection('colocations')
        .doc(colocationId)
        .collection('messages')
        .orderBy('sentAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => MessageModel.fromFirestore(d)).toList());
  }

  Future<void> sendMessage(String colocationId, MessageModel message) async {
    await _firestore
        .collection('colocations')
        .doc(colocationId)
        .collection('messages')
        .add(message.toMap());
  }
}
