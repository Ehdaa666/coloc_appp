import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../models/document_model.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Pick a file from the user's device.
  // Current implementation uses `image_picker` to select images from gallery.
  // Returns `null` if the user cancels or if no file was selected.
  Future<File?> pickFile() async {
    try {
      final picker = ImagePicker();
      final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return null;
      return File(picked.path);
    } catch (_) {
      return null;
    }
  }

  Future<void> uploadDocument({
    required String colocationId,
    required String uploadedBy,
    required File file,
    required String fileName,
    required DocumentType type,
  }) async {
    final ref =
        _storage.ref().child('colocations/$colocationId/documents/$fileName');
    await ref.putFile(file);
    final url = await ref.getDownloadURL();

    final doc = DocumentModel(
      id: '',
      colocationId: colocationId,
      name: fileName,
      url: url,
      uploadedBy: uploadedBy,
      type: type,
      fileSize: file.lengthSync().toDouble(),
      uploadedAt: DateTime.now(),
    );

    await _firestore
        .collection('colocations')
        .doc(colocationId)
        .collection('documents')
        .add(doc.toMap());
  }

  Stream<List<DocumentModel>> getColocationDocuments(String colocationId) {
    return _firestore
        .collection('colocations')
        .doc(colocationId)
        .collection('documents')
        .orderBy('uploadedAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => DocumentModel.fromFirestore(d)).toList());
  }
}
