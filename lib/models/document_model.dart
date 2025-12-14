import 'package:cloud_firestore/cloud_firestore.dart';

enum DocumentType { contract, invoice, other }

class DocumentModel {
  final String id;
  final String colocationId;
  final String name;
  final String url;
  final String uploadedBy;
  final DocumentType type;
  final double? fileSize; // en bytes
  final DateTime uploadedAt;

  DocumentModel({
    required this.id,
    required this.colocationId,
    required this.name,
    required this.url,
    required this.uploadedBy,
    this.type = DocumentType.other,
    this.fileSize,
    required this.uploadedAt,
  });

  factory DocumentModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return DocumentModel(
      id: doc.id,
      colocationId: data['colocationId'] ?? '',
      name: data['name'] ?? '',
      url: data['url'] ?? '',
      uploadedBy: data['uploadedBy'] ?? '',
      type: DocumentType.values.firstWhere(
        (e) => e.toString() == 'DocumentType.${data['type']}',
        orElse: () => DocumentType.other,
      ),
      fileSize: data['fileSize']?.toDouble(),
      uploadedAt: (data['uploadedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'colocationId': colocationId,
      'name': name,
      'url': url,
      'uploadedBy': uploadedBy,
      'type': type.toString().split('.').last,
      'fileSize': fileSize,
      'uploadedAt': Timestamp.fromDate(uploadedAt),
    };
  }

  // Helper pour formater la taille du fichier
  String get formattedFileSize {
    if (fileSize == null) return 'Taille inconnue';
    if (fileSize! < 1024) return '${fileSize!.toStringAsFixed(0)} B';
    if (fileSize! < 1024 * 1024) {
      return '${(fileSize! / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSize! / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  // Helper pour obtenir le nom du type
  static String getTypeName(DocumentType type) {
    switch (type) {
      case DocumentType.contract:
        return 'Contrat';
      case DocumentType.invoice:
        return 'Facture';
      case DocumentType.other:
        return 'Autre';
    }
  }

  DocumentModel copyWith({
    String? id,
    String? colocationId,
    String? name,
    String? url,
    String? uploadedBy,
    DocumentType? type,
    double? fileSize,
    DateTime? uploadedAt,
  }) {
    return DocumentModel(
      id: id ?? this.id,
      colocationId: colocationId ?? this.colocationId,
      name: name ?? this.name,
      url: url ?? this.url,
      uploadedBy: uploadedBy ?? this.uploadedBy,
      type: type ?? this.type,
      fileSize: fileSize ?? this.fileSize,
      uploadedAt: uploadedAt ?? this.uploadedAt,
    );
  }
}
