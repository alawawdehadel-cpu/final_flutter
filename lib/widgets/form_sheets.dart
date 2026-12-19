import 'package:flutter/material.dart';

import '../logic/validators.dart';
import '../models/destination.dart';
import '../models/trip.dart';
import '../utils/formatters.dart';

// 12.0 -> "12" and 12.5 -> "12.5" (to fill a text field with a number).
String numberText(double value) {
  if (value == value.roundToDouble()) {
    return value.round().toString();
  }
  return value.toString();
}

// ======================= Activity form =======================

// Opens the activity form from the bottom of the screen.
// Gives back the new activity, or null if the user closed the form.
Future<PlannedActivity?> showActivityForm(BuildContext context, String slot, PlannedActivity? oldActivity) {
  return showModalBottomSheet<PlannedActivity>(
    context: context,
    isScrollControlled: true, // lets the form move up above the keyboard
    builder: (context) => ActivityForm(slot: slot, oldActivity: oldActivity),
  );
}

class ActivityForm extends StatefulWidget {
  final String slot;
  final PlannedActivity? oldActivity; // null = add a new activity

  const ActivityForm({super.key, required this.slot, this.oldActivity});

  @override
  State<ActivityForm> createState() => _ActivityFormState();
}

class _ActivityFormState extends State<ActivityForm> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final costController = TextEditingController(text: '0');
  String slot = 'Morning';
  bool outdoor = true;

  @override
  void initState() {
    super.initState();
    slot = widget.slot;
    // Editing: fill the form with the old values.
    if (widget.oldActivity != null) {
      nameController.text = widget.oldActivity!.name;
      costController.text = numberText(widget.oldActivity!.cost);
      slot = widget.oldActivity!.slot;
      outdoor = widget.oldActivity!.outdoor;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    costController.dispose();
    super.dispose();
  }

  void save() {
    if (!formKey.currentState!.validate()) {
      return;
    }
    PlannedActivity activity = PlannedActivity(
      id: widget.oldActivity == null ? newId() : widget.oldActivity!.id,
      name: nameController.text.trim(),
      slot: slot,
      outdoor: outdoor,
      cost: double.parse(costController.text.trim()),
      done: widget.oldActivity == null ? false : widget.oldActivity!.done,
      reason: 'You added this activity.',
    );
    Navigator.pop(context, activity);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Moves the form up when the keyboard opens.
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.oldActivity == null ? 'Add activity' : 'Edit activity',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Activity name *', border: OutlineInputBorder()),
                validator: validateName,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: slot,
                decoration: const InputDecoration(labelText: 'Time of day', border: OutlineInputBorder()),
                items: daySlots.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (value) {
                  setState(() {
                    slot = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: costController,
                decoration: const InputDecoration(
                  labelText: 'Cost per person',
                  suffixText: 'JOD',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: validateCost,
              ),
              SwitchListTile(
                title: const Text('Outdoor activity'),
                value: outdoor,
                onChanged: (value) {
                  setState(() {
                    outdoor = value;
                  });
                },
              ),
              const SizedBox(height: 8),
              FilledButton(onPressed: save, child: const Text('Save activity')),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================= Expense form =======================

// Opens the expense form. Gives back the expense, or null if closed.
Future<Expense?> showExpenseForm(BuildContext context, Expense? oldExpense) {
  return showModalBottomSheet<Expense>(
    context: context,
    isScrollControlled: true,
    builder: (context) => ExpenseForm(oldExpense: oldExpense),
  );
}

class ExpenseForm extends StatefulWidget {
  final Expense? oldExpense; // null = add a new expense

  const ExpenseForm({super.key, this.oldExpense});

  @override
  State<ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<ExpenseForm> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final amountController = TextEditingController();
  final notesController = TextEditingController();
  String category = 'Food';
  DateTime date = DateUtils.dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    // Editing: fill the form with the old values.
    if (widget.oldExpense != null) {
      nameController.text = widget.oldExpense!.name;
      amountController.text = numberText(widget.oldExpense!.amount);
      notesController.text = widget.oldExpense!.notes;
      category = widget.oldExpense!.category;
      date = widget.oldExpense!.date;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    amountController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        date = picked;
      });
    }
  }

  void save() {
    if (!formKey.currentState!.validate()) {
      return;
    }
    Expense expense = Expense(
      id: widget.oldExpense == null ? newId() : widget.oldExpense!.id,
      name: nameController.text.trim(),
      amount: double.parse(amountController.text.trim()),
      category: category,
      date: date,
      notes: notesController.text.trim(),
    );
    Navigator.pop(context, expense);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.oldExpense == null ? 'Add expense' : 'Edit expense',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Expense name *', border: OutlineInputBorder()),
                validator: validateName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: amountController,
                decoration: const InputDecoration(
                  labelText: 'Amount *',
                  suffixText: 'JOD',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: validateAmount,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                items: expenseCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (value) {
                  setState(() {
                    category = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: pickDate,
                icon: const Icon(Icons.calendar_today),
                label: Text('Date: ${dayDate(date)}'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: notesController,
                decoration: const InputDecoration(labelText: 'Notes (optional)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: save, child: const Text('Save expense')),
            ],
          ),
        ),
      ),
    );
  }
}
