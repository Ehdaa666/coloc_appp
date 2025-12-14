import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../services/task_service.dart';
import '../../models/task_model.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import 'add_task_screen.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final colocationId = authProvider.currentUser?.colocationId;

    if (colocationId == null) {
      return const Scaffold(
        body: Center(
          child: Text('Aucune colocation'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tâches'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () async {
              // Simple filter chooser (non-persistent)
              await showDialog<void>(
                context: context,
                builder: (context) => SimpleDialog(
                  title: const Text('Filtrer les tâches'),
                  children: [
                    SimpleDialogOption(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Toutes'),
                    ),
                    SimpleDialogOption(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('En attente'),
                    ),
                    SimpleDialogOption(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('En cours'),
                    ),
                    SimpleDialogOption(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Terminées'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<TaskModel>>(
        stream: TaskService().getColocationTasks(colocationId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Chargement des tâches...');
          }

          if (snapshot.hasError) {
            return CustomErrorWidget(
              message: 'Erreur lors du chargement des tâches',
              onRetry: () {},
            );
          }

          final tasks = snapshot.data ?? [];

          if (tasks.isEmpty) {
            return EmptyStateWidget(
              message: 'Aucune tâche pour le moment',
              icon: Icons.task_alt,
              actionText: 'Ajouter une tâche',
              onAction: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddTaskScreen(),
                  ),
                );
              },
            );
          }

          // Grouper par statut
          final pendingTasks =
              tasks.where((t) => t.status == TaskStatus.pending).toList();
          final inProgressTasks =
              tasks.where((t) => t.status == TaskStatus.inProgress).toList();
          final completedTasks =
              tasks.where((t) => t.status == TaskStatus.completed).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (pendingTasks.isNotEmpty) ...[
                _SectionHeader(
                  title: 'En attente',
                  count: pendingTasks.length,
                  color: AppColors.warning,
                ),
                ...pendingTasks.map((task) => _TaskCard(task: task)),
                const SizedBox(height: 24),
              ],
              if (inProgressTasks.isNotEmpty) ...[
                _SectionHeader(
                  title: 'En cours',
                  count: inProgressTasks.length,
                  color: AppColors.info,
                ),
                ...inProgressTasks.map((task) => _TaskCard(task: task)),
                const SizedBox(height: 24),
              ],
              if (completedTasks.isNotEmpty) ...[
                _SectionHeader(
                  title: 'Terminées',
                  count: completedTasks.length,
                  color: AppColors.success,
                ),
                ...completedTasks.map((task) => _TaskCard(task: task)),
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddTaskScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withAlpha((0.2 * 255).round()),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              count.toString(),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskModel task;

  const _TaskCard({required this.task});

  Color _getPriorityColor() {
    switch (task.priority) {
      case TaskPriority.high:
        return AppColors.priorityHigh;
      case TaskPriority.medium:
        return AppColors.priorityMedium;
      case TaskPriority.low:
        return AppColors.priorityLow;
    }
  }

  IconData _getStatusIcon() {
    switch (task.status) {
      case TaskStatus.pending:
        return Icons.circle_outlined;
      case TaskStatus.inProgress:
        return Icons.access_time;
      case TaskStatus.completed:
        return Icons.check_circle;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          // Show task details in a bottom sheet
          showModalBottomSheet(
            context: context,
            builder: (context) => Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(task.title,
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  if (task.description != null) Text(task.description!),
                  const SizedBox(height: 8),
                  if (task.dueDate != null)
                    Text(
                        'Échéance: ${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}'),
                  const SizedBox(height: 8),
                  Text('Priorité: ${task.priority.name}'),
                  const SizedBox(height: 8),
                  Text('Statut: ${task.status.name}'),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Fermer'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    _getStatusIcon(),
                    color: task.status == TaskStatus.completed
                        ? AppColors.success
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            decoration: task.status == TaskStatus.completed
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                    ),
                  ),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _getPriorityColor(),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              if (task.description != null) ...[
                const SizedBox(height: 8),
                Text(
                  task.description!,
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  if (task.dueDate != null) ...[
                    Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: task.isOverdue
                          ? AppColors.error
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}',
                      style: TextStyle(
                        fontSize: 12,
                        color: task.isOverdue
                            ? AppColors.error
                            : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  const Icon(Icons.person_outline,
                      size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    'Assigné',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
