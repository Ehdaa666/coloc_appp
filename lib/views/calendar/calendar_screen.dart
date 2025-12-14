import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _selectedDay;
  late DateTime _focusedDay;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Map<DateTime, List<Map<String, dynamic>>> _events = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _focusedDay = DateTime.now();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    // FIX: Get auth provider before async operations
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final colocationId = authProvider.currentUser?.colocationId;

    if (colocationId == null) return;

    try {
      final snapshot = await _firestore
          .collection('events')
          .where('colocationId', isEqualTo: colocationId)
          .get();

      _events.clear();
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final startDate = (data['startDate'] as Timestamp).toDate();
        final dateOnly =
            DateTime(startDate.year, startDate.month, startDate.day);

        if (!_events.containsKey(dateOnly)) {
          _events[dateOnly] = [];
        }
        _events[dateOnly]!.add({
          'id': doc.id,
          ...data,
        });
      }

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  List<Map<String, dynamic>> _getEventsForDay(DateTime day) {
    return _events[DateTime(day.year, day.month, day.day)] ?? [];
  }

  void _openAddEventDialog() {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    String eventType = 'meeting';

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Ajouter un événement'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    hintText: 'Titre',
                    prefixIcon: Icon(Icons.title),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    hintText: 'Description',
                    prefixIcon: Icon(Icons.description),
                    border: OutlineInputBorder(),
                  ),
                  minLines: 2,
                  maxLines: 4,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: eventType,
                  items: const [
                    DropdownMenuItem(value: 'meeting', child: Text('Réunion')),
                    DropdownMenuItem(
                        value: 'payment_due',
                        child: Text('Paiement à effectuer')),
                    DropdownMenuItem(
                        value: 'birthday', child: Text('Anniversaire')),
                    DropdownMenuItem(value: 'other', child: Text('Autre')),
                  ],
                  onChanged: (value) {
                    setDialogState(() {
                      eventType = value ?? 'meeting';
                    });
                  },
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.category),
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => _handleAddEvent(
                dialogContext,
                titleController.text,
                descriptionController.text,
                eventType,
              ),
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleAddEvent(
    BuildContext dialogContext,
    String title,
    String description,
    String eventType,
  ) async {
    if (title.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(dialogContext).showSnackBar(
          const SnackBar(content: Text('Veuillez entrer un titre')),
        );
      }
      return;
    }

    // FIX: Get auth provider before async operations
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    final colocationId = user?.colocationId;

    if (colocationId == null || user == null) return;

    try {
      await _firestore.collection('events').add({
        'colocationId': colocationId,
        'title': title.trim(),
        'description': description.trim(),
        'type': eventType,
        'startDate': Timestamp.fromDate(_selectedDay),
        'endDate': Timestamp.fromDate(_selectedDay),
        'location': 'Colocation',
        'createdBy': user.id,
        'participants': [user.id],
        'reminders': [],
        'isRecurring': false,
        'recurringPattern': null,
        'color': '#FF5722',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pop(dialogContext);
        _loadEvents();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(dialogContext).showSnackBar(
          SnackBar(content: Text('Erreur: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _deleteEvent(String eventId) async {
    try {
      await _firestore.collection('events').doc(eventId).delete();
      _loadEvents();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final colocationId = authProvider.currentUser?.colocationId;

    if (colocationId == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Calendrier'),
          backgroundColor: AppColors.primary,
        ),
        body: const Center(
          child: Text('Aucune colocation'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendrier'),
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: TableCalendar(
              firstDay: DateTime.utc(2024, 1, 1),
              lastDay: DateTime.utc(2026, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) {
                return isSameDay(_selectedDay, day);
              },
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              onPageChanged: (focusedDay) {
                _focusedDay = focusedDay;
              },
              eventLoader: _getEventsForDay,
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              calendarStyle: CalendarStyle(
                selectedDecoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                todayDecoration: BoxDecoration(
                  color: AppColors.primary.withAlpha((0.3 * 255).round()),
                  shape: BoxShape.circle,
                ),
                markerDecoration: BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Événements du ${_selectedDay.day}/${_selectedDay.month}/${_selectedDay.year}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  ..._getEventsForDay(_selectedDay).map(
                    (event) => Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: ListTile(
                        leading: Icon(
                          event['type'] == 'meeting'
                              ? Icons.people
                              : event['type'] == 'payment_due'
                                  ? Icons.payment
                                  : Icons.event,
                          color: AppColors.primary,
                        ),
                        title: Text(event['title']),
                        subtitle: Text(
                          event['description'] ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: PopupMenuButton(
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              child: const Text('Supprimer'),
                              onTap: () => _deleteEvent(event['id']),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_getEventsForDay(_selectedDay).isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        'Aucun événement ce jour',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        // FIX: Remove the arguments - _openAddEventDialog takes no parameters
        onPressed: _openAddEventDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
