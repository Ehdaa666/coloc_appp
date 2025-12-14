import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/colocation_provider.dart';
import '../../widgets/loading_widget.dart';

class ColocationSettingsScreen extends StatefulWidget {
  const ColocationSettingsScreen({super.key});

  @override
  State<ColocationSettingsScreen> createState() =>
      _ColocationSettingsScreenState();
}

class _ColocationSettingsScreenState extends State<ColocationSettingsScreen> {
  @override
  void initState() {
    super.initState();
    _loadColocation();
  }

  Future<void> _loadColocation() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final colocationProvider =
        Provider.of<ColocationProvider>(context, listen: false);
    final colocationId = authProvider.currentUser?.colocationId;

    if (colocationId != null) {
      await colocationProvider.loadColocation(colocationId);
    }
  }

  void _copyInviteCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Code d\'invitation copié !'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  Future<void> _removeMember(String memberId, String memberName) async {
    // Capture providers and necessary IDs before awaiting the confirmation dialog
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final colocationProvider =
        Provider.of<ColocationProvider>(context, listen: false);
    final colocationId = authProvider.currentUser?.colocationId;
    final adminId = authProvider.currentUser?.id;

    if (colocationId == null || adminId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ce membre'),
        content: Text(
          'Êtes-vous sûr de vouloir retirer $memberName de la colocation ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final success = await colocationProvider.removeMember(
      colocationId: colocationId,
      memberId: memberId,
      adminId: adminId,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? '$memberName a été retiré de la colocation'
              : 'Erreur lors de la suppression',
        ),
        backgroundColor: success ? AppColors.success : AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final colocationProvider = Provider.of<ColocationProvider>(context);

    if (colocationProvider.isLoading) {
      return const Scaffold(
        appBar: null,
        body: LoadingWidget(message: 'Chargement...'),
      );
    }

    final colocation = colocationProvider.currentColocation;
    final members = colocationProvider.members;
    final currentUser = authProvider.currentUser;
    final isAdmin = currentUser?.id == colocation?.adminId;

    if (colocation == null) {
      return const Scaffold(
        body: Center(child: Text('Aucune colocation')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres de la colocation'),
      ),
      body: ListView(
        children: [
          // En-tête
          Container(
            padding: const EdgeInsets.all(24),
            color: AppColors.primary.withAlpha((0.1 * 255).round()),
            child: Column(
              children: [
                const Icon(
                  Icons.home_work,
                  size: 60,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  colocation.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Créée le ${colocation.createdAt.day}/${colocation.createdAt.month}/${colocation.createdAt.year}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Code d'invitation
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.vpn_key, color: AppColors.primary),
                title: const Text('Code d\'invitation'),
                subtitle: Text(
                  colocation.inviteCode ?? '—',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.copy),
                  onPressed: () => _copyInviteCode(colocation.inviteCode ?? ''),
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Membres
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'MEMBRES (${members.length})',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),

          const SizedBox(height: 8),

          ...members.map((member) {
            final isMemberAdmin = member.id == colocation.adminId;
            final isCurrentUser = member.id == currentUser?.id;

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: isMemberAdmin
                      ? AppColors.primary
                      : AppColors.secondary.withAlpha((0.2 * 255).round()),
                  child: Text(
                    member.name[0].toUpperCase(),
                    style: TextStyle(
                      color:
                          isMemberAdmin ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Row(
                  children: [
                    Text(member.name),
                    if (isCurrentUser) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.info.withAlpha((0.2 * 255).round()),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Vous',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.info,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                subtitle: Text(member.email),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isMemberAdmin)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color:
                              AppColors.primary.withAlpha((0.2 * 255).round()),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Admin',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    if (isAdmin && !isMemberAdmin && !isCurrentUser)
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        color: AppColors.error,
                        onPressed: () => _removeMember(member.id, member.name),
                      ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
