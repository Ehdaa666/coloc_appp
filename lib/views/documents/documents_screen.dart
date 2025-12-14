import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../services/storage_service.dart';
import '../../models/document_model.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  Future<void> _uploadDocument() async {
    final storageService = StorageService();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final scaffold = ScaffoldMessenger.of(context);

    try {
      // Open file picker (currently selects images from gallery)
      final file = await storageService.pickFile();

      if (file == null) {
        scaffold.showSnackBar(
          const SnackBar(
            content: Text('Aucun fichier sélectionné'),
            backgroundColor: AppColors.info,
          ),
        );
        return;
      }

      final colocationId = authProvider.currentUser?.colocationId;
      final userId = authProvider.currentUser?.id;

      if (colocationId == null || userId == null) return;

      // Afficher un dialog de chargement
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) =>
            const LoadingWidget(message: 'Upload en cours...'),
      );

      // Upload le document
      await storageService.uploadDocument(
        colocationId: colocationId,
        uploadedBy: userId,
        file: file,
        fileName: file.path.split('/').last,
        type: DocumentType.other,
      );

      if (!mounted) return;
      Navigator.pop(context); // Fermer le dialog
      scaffold.showSnackBar(
        const SnackBar(
          content: Text('Document uploadé avec succès !'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Fermer le dialog
      scaffold.showSnackBar(
        SnackBar(
          content: Text('Erreur: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final colocationId = authProvider.currentUser?.colocationId;

    if (colocationId == null) {
      return const Scaffold(
        body: Center(child: Text('Aucune colocation')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Documents'),
      ),
      body: StreamBuilder<List<DocumentModel>>(
        stream: StorageService().getColocationDocuments(colocationId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Chargement...');
          }

          if (snapshot.hasError) {
            return CustomErrorWidget(
              message: 'Erreur lors du chargement',
              onRetry: () {},
            );
          }

          final documents = snapshot.data ?? [];

          if (documents.isEmpty) {
            return EmptyStateWidget(
              message: 'Aucun document partagé',
              icon: Icons.folder_open,
              actionText: 'Ajouter un document',
              onAction: () => _uploadDocument(),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: documents.length,
            itemBuilder: (context, index) {
              return _DocumentCard(document: documents[index]);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _uploadDocument(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  final DocumentModel document;

  const _DocumentCard({required this.document});

  IconData _getFileIcon() {
    if (document.name.endsWith('.pdf')) return Icons.picture_as_pdf;
    if (document.name.endsWith('.doc') || document.name.endsWith('.docx')) {
      return Icons.description;
    }
    if (document.name.endsWith('.jpg') || document.name.endsWith('.png')) {
      return Icons.image;
    }
    return Icons.insert_drive_file;
  }

  Color _getFileColor() {
    if (document.name.endsWith('.pdf')) return Colors.red;
    if (document.name.endsWith('.doc') || document.name.endsWith('.docx')) {
      return Colors.blue;
    }
    if (document.name.endsWith('.jpg') || document.name.endsWith('.png')) {
      return Colors.purple;
    }
    return AppColors.textSecondary;
  }

  Future<void> _openDocument() async {
    final uri = Uri.parse(document.url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: _getFileColor().withAlpha((0.1 * 255).round()),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(_getFileIcon(), color: _getFileColor()),
        ),
        title: Text(
          document.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(document.formattedFileSize),
            Text(
              '${document.uploadedAt.day}/${document.uploadedAt.month}/${document.uploadedAt.year}',
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.download),
          onPressed: _openDocument,
        ),
        onTap: _openDocument,
      ),
    );
  }
}
