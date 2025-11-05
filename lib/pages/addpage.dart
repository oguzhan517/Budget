import 'package:budget/models/budget_hive_model.dart';
import 'package:budget/riverpod/budget_provider.dart/hive_budget_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

// Page for adding a new income or expense record
class AddPage extends ConsumerStatefulWidget {
  const AddPage({super.key});

  @override
  ConsumerState<AddPage> createState() => _AddPageState();
}

class _AddPageState extends ConsumerState<AddPage> {
  // Form and input controllers
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();

  // State variables for date, category, and type
  DateTime? _selectedDate;
  bool _isIncome = true;
  String? _selectedCategory;

  // Generate unique ID for each record
  String _generateId() => const Uuid().v1();

  // Show date picker for selecting transaction date
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year),
      lastDate: DateTime(now.year + 1),
      helpText: 'Select Date',
      cancelText: 'Cancel',
      confirmText: 'Select',
      builder: (context, child) {
        // Center the picker in wide layouts (like web or tablet)
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: child!,
          ),
        );
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  // Submit the form and save the record to Hive via Riverpod
  void _submitForm(WidgetRef ref) {
    if (!_formKey.currentState!.validate()) return;

    // Create a new budget record model
    final budget = BudgetHiveModel(
      categories: _selectedCategory.toString(),
      id: _generateId(),
      name: _nameController.text.trim(),
      date: _selectedDate ?? DateTime.now(),
      isIncome: _isIncome,
      amount: double.parse(_amountController.text.trim()),
    );

    // Add record using the provider
    ref.read(hiveBudgetProvider.notifier).addBudget(budget);

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isIncome ? "Income added successfully" : "Expense added successfully",
        ),
        backgroundColor: _isIncome ? Colors.green[600] : Colors.red[600],
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );

    // Reset form fields
    _formKey.currentState!.reset();
    _nameController.clear();
    _descriptionController.clear();
    _amountController.clear();
    setState(() {
      _selectedDate = null;
      _isIncome = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd.MM.yyyy'); // Format for displaying date

    return Scaffold(
      appBar: AppBar(
        title: const Text("Add New Record"),
        centerTitle: true,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Name input field
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: "Name",
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) => val == null || val.trim().isEmpty
                              ? "Required field"
                              : null,
                        ),
                        const SizedBox(height: 12),

                        // Category dropdown (only for expenses)
                        Row(
                          children: [
                            !_isIncome
                                ? DropdownButton(
                                    hint: const Text('Select'),
                                    value: _selectedCategory,
                                    items: Categories.values.map((type) {
                                      return DropdownMenuItem(
                                        value: type.name,
                                        child: Text(type.name),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedCategory = value;
                                      });
                                    })
                                : const Text(
                                    "Switch to expense to select a category.")
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Amount input field
                        TextFormField(
                          controller: _amountController,
                          decoration: const InputDecoration(
                            labelText: "Amount (₺)",
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return "Amount required";
                            }
                            final parsed = double.tryParse(val);
                            if (parsed == null || parsed <= 0) {
                              return "Enter a valid amount";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // Date picker field
                        InkWell(
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(8),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: "Date",
                              border: OutlineInputBorder(),
                            ),
                            child: Text(
                              _selectedDate == null
                                  ? 'No date selected'
                                  : fmt.format(_selectedDate!),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Switch between income or expense
                        SwitchListTile(
                          title: const Text("Is Income?"),
                          value: _isIncome,
                          onChanged: (val) => setState(() => _isIncome = val),
                        ),
                        const SizedBox(height: 20),

                        // Submit button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _submitForm(ref),
                            icon: const Icon(Icons.add),
                            label: const Text("Add"),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
