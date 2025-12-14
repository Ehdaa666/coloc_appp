import 'package:flutter/material.dart';
import '../../services/firebase_init_service.dart';

/// Écran pour initialiser la base de données Firebase
/// À utiliser UNIQUEMENT en développement
class InitDatabaseScreen extends StatefulWidget {
  const InitDatabaseScreen({super.key});

  @override
  State<InitDatabaseScreen> createState() => _InitDatabaseScreenState();
}

class _InitDatabaseScreenState extends State<InitDatabaseScreen> {
  bool _isInitializing = false;
  String _statusMessage = '';
  bool _initSuccess = false;

  // Instance du service d'initialisation
  final _initService = FirebaseInitService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Initialisation Firebase'),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              Navigator.of(context).pushReplacementNamed('/');
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Icône
              Icon(
                _initSuccess ? Icons.check_circle : Icons.storage,
                size: 100,
                color: _initSuccess ? Colors.green : Colors.deepPurple,
              ),
              const SizedBox(height: 32),

              // Titre
              Text(
                'Initialisation de la Base de Données',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // Description
              Text(
                'Cette action va créer la structure complète de la base de données Firebase avec des données de test.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              // Avertissement
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade300),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber, color: Colors.orange.shade700),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Attention: À utiliser uniquement en développement!',
                        style: TextStyle(
                          color: Colors.orange.shade900,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Message de statut
              if (_statusMessage.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _initSuccess
                        ? Colors.green.shade50
                        : Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _statusMessage,
                    style: TextStyle(
                      color: _initSuccess
                          ? Colors.green.shade900
                          : Colors.blue.shade900,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              const SizedBox(height: 32),

              // Bouton Initialiser
              ElevatedButton(
                onPressed: _isInitializing ? null : _initializeDatabase,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isInitializing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Initialiser la Base de Données',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
              const SizedBox(height: 16),

              // Bouton Aller à l'app
              if (_initSuccess)
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacementNamed('/');
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.deepPurple,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Aller à l\'application',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Initialise la base de données
  Future<void> _initializeDatabase() async {
    setState(() {
      _isInitializing = true;
      _statusMessage = 'Initialisation en cours...';
      _initSuccess = false;
    });

    try {
      // Appel au service d'initialisation
      await _initService.initializeFirebaseStructure();

      if (mounted) {
        setState(() {
          _statusMessage = '✅ Base de données initialisée avec succès!';
          _initSuccess = true;
        });

        // Afficher un snackbar de succès
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Base de données initialisée avec succès!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusMessage = '❌ Erreur: $e';
          _initSuccess = false;
        });

        // Afficher un dialog d'erreur
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Erreur'),
            content:
                Text('Impossible d\'initialiser la base de données:\n\n$e'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    }
  }
}
