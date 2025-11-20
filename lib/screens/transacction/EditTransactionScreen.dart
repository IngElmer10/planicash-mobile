import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/AccountGetModel.dart';
import '../../models/CategoryModel.dart' show Category;
import '../../models/transactionGetByMonth.dart' hide Category;
import '../../providers/accountProvider.dart';
import '../../providers/transactionProvider.dart';
import '../../services/categoryService.dart';

class EditTransactionScreen extends StatefulWidget {
  final TransactionGetByMonth transaction;

  const EditTransactionScreen({super.key, required this.transaction});

  @override
  State<EditTransactionScreen> createState() => _EditTransactionScreenState();
}

class _EditTransactionScreenState extends State<EditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final CategoryService _categoryService = CategoryService();

  String _selectedType = 'egreso';
  Category? _selectedCategory;
  late DateTime _selectedDate;
  List<Category> _categories = [];
  bool _isLoadingCategories = false;
  String? _categoryError;

  @override
  void initState() {
    super.initState();
    // Inicializar con los valores de la transacción
    // Convertir amount de String a número para mostrarlo
    _amountController.text = widget.transaction.amount.toString();
    _descriptionController.text = widget.transaction.description;
    _selectedType = widget.transaction.type.toLowerCase() == 'income' || 
                   widget.transaction.type.toLowerCase() == 'ingreso'
        ? 'ingreso'
        : 'egreso';
    _selectedDate = DateTime(
      widget.transaction.date.year,
      widget.transaction.date.month,
      widget.transaction.date.day,
    );
    _loadCategories();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoadingCategories = true;
      _categoryError = null;
    });
    try {
      _categories = await _categoryService.getCategories();
      // Seleccionar la categoría actual
      if (_categories.isNotEmpty) {
        try {
          _selectedCategory = _categories.firstWhere(
            (cat) => cat.id == widget.transaction.idCategory,
          );
        } catch (e) {
          // Si no se encuentra, usar la primera disponible
          _selectedCategory = _categories.first;
        }
      }
    } catch (e) {
      _categoryError = e.toString();
    } finally {
      setState(() {
        _isLoadingCategories = false;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: const Locale('es', 'ES'),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _updateTransaction() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, selecciona una categoría.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final transactionProvider =
        Provider.of<TransactionProvider>(context, listen: false);
    final accountProvider =
        Provider.of<AccountProvider>(context, listen: false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final amount = double.parse(_amountController.text);
      final dateToSend = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        12,
        0,
        0,
      );

      final success = await transactionProvider.updateTransaction(
        transactionId: widget.transaction.id,
        accountId: widget.transaction.idAccount,
        amount: amount,
        description: _descriptionController.text.trim(),
        date: dateToSend,
        type: _selectedType,
        categoryId: _selectedCategory!.id,
      );

      if (context.mounted) Navigator.pop(context);

      if (success) {
        await accountProvider.refreshAccounts();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Transacción actualizada exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${transactionProvider.errorMessage}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) Navigator.pop(context);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error inesperado: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountProvider = Provider.of<AccountProvider>(context);
    final selectedAccount = accountProvider.accounts
        .firstWhere((acc) => acc.id == widget.transaction.idAccount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Transacción'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoadingCategories
          ? const Center(child: CircularProgressIndicator())
          : _categoryError != null
              ? Center(child: Text('Error al cargar categorías: $_categoryError'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cuenta: ${selectedAccount.name}',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _amountController,
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: 'Monto',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            prefixIcon: const Icon(CupertinoIcons.money_dollar),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor ingresa el monto';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Ingresa un número válido';
                            }
                            if (double.parse(value) <= 0) {
                              return 'El monto debe ser mayor a 0';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _descriptionController,
                          decoration: InputDecoration(
                            labelText: 'Descripción',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            prefixIcon: const Icon(CupertinoIcons.text_alignleft),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor ingresa una descripción';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Tipo de Transacción',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: RadioListTile<String>(
                                title: const Text('Ingreso'),
                                value: 'ingreso',
                                groupValue: _selectedType,
                                onChanged: (value) {
                                  setState(() {
                                    _selectedType = value!;
                                  });
                                },
                              ),
                            ),
                            Expanded(
                              child: RadioListTile<String>(
                                title: const Text('Egreso'),
                                value: 'egreso',
                                groupValue: _selectedType,
                                onChanged: (value) {
                                  setState(() {
                                    _selectedType = value!;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<Category>(
                          initialValue: _selectedCategory,
                          decoration: InputDecoration(
                            labelText: 'Categoría',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            prefixIcon: const Icon(CupertinoIcons.tag),
                          ),
                          items: _categories.map((category) {
                            return DropdownMenuItem<Category>(
                              value: category,
                              child: Text(category.name),
                            );
                          }).toList(),
                          onChanged: (Category? newValue) {
                            setState(() {
                              _selectedCategory = newValue;
                            });
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Por favor selecciona una categoría';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        ListTile(
                          title: const Text('Fecha de la Transacción'),
                          subtitle: Text(
                            DateFormat('dd/MM/yyyy').format(_selectedDate),
                          ),
                          trailing: const Icon(CupertinoIcons.calendar),
                          onTap: () => _selectDate(context),
                        ),
                        const SizedBox(height: 30),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: _updateTransaction,
                            icon: const Icon(CupertinoIcons.check_mark),
                            label: const Text(
                              'Guardar Cambios',
                              style: TextStyle(fontSize: 16),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}

