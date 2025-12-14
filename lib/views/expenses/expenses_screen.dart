import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../services/expense_service.dart';
import '../../models/expense_model.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import 'add_expense_screen.dart';
import 'balance_screen.dart';

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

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
        title: const Text('Dépenses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_balance_wallet),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BalanceScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<ExpenseModel>>(
        stream: ExpenseService().getColocationExpenses(colocationId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Chargement des dépenses...');
          }

          if (snapshot.hasError) {
            return CustomErrorWidget(
              message: 'Erreur lors du chargement',
              onRetry: () {},
            );
          }

          final expenses = snapshot.data ?? [];

          if (expenses.isEmpty) {
            return EmptyStateWidget(
              message: 'Aucune dépense enregistrée',
              icon: Icons.receipt_long,
              actionText: 'Ajouter une dépense',
              onAction: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddExpenseScreen(),
                  ),
                );
              },
            );
          }

          // Calculer le total
          double total =
              expenses.fold(0, (sum, expense) => sum + expense.amount);

          return Column(
            children: [
              // Carte du total
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total des dépenses',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${total.toStringAsFixed(2)} DT',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _StatItem(
                            label: 'Ce mois',
                            value: '${(total * 0.6).toStringAsFixed(0)} DT',
                          ),
                        ),
                        Expanded(
                          child: _StatItem(
                            label: 'Dépenses',
                            value: expenses.length.toString(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Liste des dépenses
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: expenses.length,
                  itemBuilder: (context, index) {
                    return _ExpenseCard(expense: expenses[index]);
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddExpenseScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _ExpenseCard extends StatelessWidget {
  final ExpenseModel expense;

  const _ExpenseCard({required this.expense});

  Color _getCategoryColor() {
    const colors = AppColors.expenseColors;
    return colors[expense.category.index % colors.length];
  }

  IconData _getCategoryIcon() {
    switch (expense.category) {
      case ExpenseCategory.groceries:
        return Icons.shopping_cart;
      case ExpenseCategory.electricity:
        return Icons.bolt;
      case ExpenseCategory.water:
        return Icons.water_drop;
      case ExpenseCategory.internet:
        return Icons.wifi;
      case ExpenseCategory.rent:
        return Icons.home;
      case ExpenseCategory.cleaning:
        return Icons.cleaning_services;
      case ExpenseCategory.other:
        return Icons.more_horiz;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _getCategoryColor().withAlpha((0.2 * 255).round()),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getCategoryIcon(),
                color: _getCategoryColor(),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ExpenseModel.getCategoryName(expense.category),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${expense.date.day}/${expense.date.month}/${expense.date.year}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${expense.amount.toStringAsFixed(2)} DT',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${expense.amountPerPerson.toStringAsFixed(2)} DT/pers',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.secondary,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
