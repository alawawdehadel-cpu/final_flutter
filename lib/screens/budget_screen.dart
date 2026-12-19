import 'package:flutter/material.dart';

import '../data/destinations.dart';
import '../models/trip.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import '../widgets/form_sheets.dart';
import 'create_trip_screen.dart';

// Tracks the money spent on one trip.
class BudgetScreen extends StatefulWidget {
  final String? tripId; // null = the user picks a trip first

  const BudgetScreen({super.key, this.tripId});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  String? tripId;

  @override
  void initState() {
    super.initState();
    tripId = widget.tripId;
  }

  // Add a new expense (oldExpense = null) or edit one.
  Future<void> openExpenseForm(Trip trip, Expense? oldExpense) async {
    Expense? expense = await showExpenseForm(context, oldExpense);
    if (expense == null || !mounted) return; // the user closed the form

    if (oldExpense == null) {
      trip.expenses.add(expense);
    } else {
      int index = trip.expenses.indexOf(oldExpense);
      trip.expenses[index] = expense;
    }
    appState.saveTrip(trip);

    if (trip.isOverBudget) {
      showMessage(context, 'Budget Exceeded by ${formatMoney(-trip.remaining)}!');
    } else {
      showMessage(context, 'Expense saved.');
    }
  }

  Future<void> deleteExpense(Trip trip, Expense expense) async {
    bool yes = await confirmDelete(context, 'Delete expense?', '“${expense.name}” will be removed.');
    if (!yes || !mounted) return;
    trip.expenses.remove(expense);
    appState.saveTrip(trip);
    showMessage(context, 'Expense deleted.');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, child) {
        Trip? trip;
        if (tripId != null) {
          trip = appState.findTrip(tripId!);
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Budget tracker')),
          body: trip == null ? buildTripPicker() : buildTracker(trip),
          floatingActionButton: trip == null
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => openExpenseForm(trip!, null),
                  icon: const Icon(Icons.add),
                  label: const Text('Add expense'),
                ),
        );
      },
    );
  }

  // Shown when no trip is chosen yet.
  Widget buildTripPicker() {
    if (appState.trips.isEmpty) {
      return EmptyView(
        icon: Icons.account_balance_wallet_outlined,
        title: 'No trips to track yet',
        message: 'Create and save a trip first, then come back here to track your expenses.',
        buttonText: 'Create a trip',
        onPressed: () => openScreen(context, const CreateTripScreen()),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Choose a trip', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        for (Trip t in appState.trips)
          Card(
            child: ListTile(
              leading: const Icon(Icons.luggage_outlined),
              title: Text(t.name),
              subtitle: Text(findDestination(t.destinationId)!.name),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                setState(() {
                  tripId = t.id;
                });
              },
            ),
          ),
      ],
    );
  }

  Widget buildTracker(Trip trip) {
    // How much of the budget is used (0.0 = nothing, 1.0 = all of it).
    double used = trip.totalSpent / trip.budget;

    // Total money for each category.
    Map<String, double> totals = {};
    for (Expense e in trip.expenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }

    // Newest expenses first.
    List<Expense> expenses = List.from(trip.expenses);
    expenses.sort((a, b) => b.date.compareTo(a.date));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        // Summary
        Card(
          color: AppColors.primary,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(trip.name, style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 4),
                Text(
                  formatMoney(trip.totalSpent),
                  style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
                ),
                Text('spent of ${formatMoney(trip.budget)}', style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 12),
                // ANIMATION: the budget progress bar.
                // LayoutBuilder tells us how wide the bar can be (in pixels).
                LayoutBuilder(
                  builder: (context, constraints) {
                    double fullWidth = constraints.maxWidth;
                    double fillWidth = fullWidth * (used > 1 ? 1 : used);

                    // The grey background of the bar (full width).
                    return Container(
                      width: fullWidth,
                      height: 8,
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      // ANIMATION: AnimatedContainer animates by itself.
                      // When "width" changes (expense added, edited or deleted),
                      // it grows or shrinks smoothly to the new width in 500 ms.
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                        width: fillWidth,
                        height: 8,
                        decoration: BoxDecoration(
                          color: trip.isOverBudget ? Colors.redAccent : Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  trip.isOverBudget
                      ? 'Over by ${formatMoney(-trip.remaining)}'
                      : '${formatMoney(trip.remaining)} left',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Warnings
        if (trip.isOverBudget)
          InfoBox(
            icon: Icons.warning_amber_rounded,
            text: 'Budget Exceeded. You are ${formatMoney(-trip.remaining)} over your budget.',
            color: AppColors.red,
          ),
        if (!trip.isOverBudget && used >= 0.8)
          InfoBox(
            icon: Icons.info_outline,
            text: 'Careful: you have used ${(used * 100).round()}% of your budget.',
            color: AppColors.orange,
          ),

        // By category
        const SectionTitle(title: 'By category'),
        if (totals.isEmpty) const Text('No expenses yet.', style: TextStyle(color: Colors.grey)),
        for (String category in totals.keys)
          ListTile(
            leading: Icon(expenseIcon(category)),
            title: Text(category),
            trailing: Text(formatMoney(totals[category]!), style: const TextStyle(fontWeight: FontWeight.bold)),
          ),

        // All expenses
        const SectionTitle(title: 'Expense history'),
        if (expenses.isEmpty) const Text('Tap “Add expense” to add one.', style: TextStyle(color: Colors.grey)),
        for (Expense e in expenses)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(expenseIcon(e.category)),
              title: Text(e.name),
              subtitle: Text('${e.category} · ${shortDate(e.date)}'),
              onTap: () => openExpenseForm(trip, e),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(formatMoney(e.amount), style: const TextStyle(fontWeight: FontWeight.bold)),
                  IconButton(
                    tooltip: 'Delete expense',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => deleteExpense(trip, e),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
