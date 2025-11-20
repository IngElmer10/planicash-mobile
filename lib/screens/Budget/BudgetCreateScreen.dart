import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:sw2_grupal_movil/models/AccountGetModel.dart';
import 'package:sw2_grupal_movil/models/CategoryModel.dart';
import 'package:sw2_grupal_movil/providers/budgetProvider.dart';
import 'package:sw2_grupal_movil/providers/accountProvider.dart';
import 'package:sw2_grupal_movil/services/categoryService.dart';

class BudgetCreateScreen extends StatefulWidget {
  const BudgetCreateScreen({super.key});

  @override
  State<BudgetCreateScreen> createState() => _BudgetCreateScreenState();
}

class _BudgetCreateScreenState extends State<BudgetCreateScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();

  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 30));
  int? _selectedAccountId;
  int? _selectedCategoryId;
  List<Category> _categories = [];
  bool _isLoading = false;
  bool _isLoadingCategories = false;
  final CategoryService _categoryService = CategoryService();

  @override
  void initState() {
    super.initState();

    // Configurar animaciones
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    // Cargar cuentas y categorías al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAccounts();
      _loadCategories();
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadAccounts() async {
    final accountProvider =
        Provider.of<AccountProvider>(context, listen: false);
    await accountProvider.fetchAccounts();

    // Seleccionar la primera cuenta por defecto si hay disponibles
    if (mounted && accountProvider.accounts.isNotEmpty) {
      setState(() {
        _selectedAccountId = accountProvider.accounts.first.id;
      });
    }

    _animationController.forward();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoadingCategories = true;
    });
    try {
      _categories = await _categoryService.getCategories();
      // Filtrar solo categorías de tipo "gasto" para presupuestos
      _categories = _categories.where((cat) => cat.type == 'gasto' || cat.type == null).toList();
    } catch (e) {
      // Manejar error silenciosamente o mostrar mensaje
    } finally {
      setState(() {
        _isLoadingCategories = false;
      });
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _endDate,
      firstDate: isStartDate ? DateTime.now() : _startDate,
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).primaryColor,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          // Ajustar la fecha de finalización si es necesario
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate.add(const Duration(days: 7));
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _createBudget() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final budgetProvider =
          Provider.of<BudgetProvider>(context, listen: false);
      final amount = int.parse(_amountController.text.replaceAll(',', ''));

      // Normalizar fechas a medianoche en hora local para evitar problemas de timezone
      final startDateNormalized = DateTime(
        _startDate.year,
        _startDate.month,
        _startDate.day,
        0,
        0,
        0,
      );
      final endDateNormalized = DateTime(
        _endDate.year,
        _endDate.month,
        _endDate.day,
        23,
        59,
        59,
      );

      if (_selectedCategoryId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor selecciona una categoría'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final result = await budgetProvider.createBudget(
        amount: amount,
        description: _descriptionController.text.trim(),
        startDate: startDateNormalized,
        endDate: endDateNormalized,
        idAccount: _selectedAccountId!,
        idCategory: _selectedCategoryId!,
      );

      if (result && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Presupuesto creado con éxito!'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context, true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al crear el presupuesto: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF2E2E2E) : Colors.grey[50],
      appBar: AppBar(
        title: const Text('Crear Presupuesto'),
        elevation: 0,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Consumer<AccountProvider>(
            builder: (context, accountProvider, child) {
              if (accountProvider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (accountProvider.accounts.isEmpty) {
                return _buildNoAccountsMessage();
              }

              return Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tarjeta principal con los campos del formulario
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Información del presupuesto',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 24),

                              // Descripción
                              _buildTextField(
                                controller: _descriptionController,
                                labelText: 'Descripción',
                                hintText: 'Ej. Gastos de alimentación',
                                prefixIcon: Icons.description,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Por favor ingresa una descripción';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 20),

                              // Monto
                              _buildTextField(
                                controller: _amountController,
                                labelText: 'Monto (S/)',
                                hintText: 'Ej. 1000',
                                prefixIcon: Icons.attach_money,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  _ThousandsSeparatorInputFormatter(),
                                ],
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Por favor ingresa un monto';
                                  }
                                  final amount =
                                      int.tryParse(value.replaceAll(',', ''));
                                  if (amount == null || amount <= 0) {
                                    return 'Por favor ingresa un monto válido';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 20),

                              // Fechas
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildDateSelector(
                                      label: 'Fecha inicial',
                                      date: _startDate,
                                      onTap: () => _selectDate(context, true),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: _buildDateSelector(
                                      label: 'Fecha final',
                                      date: _endDate,
                                      onTap: () => _selectDate(context, false),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),

                              // Selector de cuenta
                              _buildAccountSelector(accountProvider.accounts),
                              const SizedBox(height: 20),

                              // Selector de categoría
                              _buildCategorySelector(),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Botón para crear presupuesto
                      Builder(
                        builder: (context) {
                          final isDarkMode = Theme.of(context).brightness == Brightness.dark;
                          
                          return SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _createBudget,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isDarkMode ? const Color(0xFF3A3A3A) : null,
                                foregroundColor: Colors.white,
                                elevation: isDarkMode ? 6 : 0,
                                shadowColor: isDarkMode ? Colors.black.withOpacity(0.3) : null,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                            Colors.white),
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text(
                                      'Crear Presupuesto',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold),
                                    ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required String hintText,
    required IconData prefixIcon,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon: Icon(prefixIcon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        filled: true,
        fillColor: isDarkMode ? const Color(0xFF2A2A2A) : Colors.white,
      ),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
    );
  }

  Widget _buildDateSelector({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[400]!),
              borderRadius: BorderRadius.circular(12),
              color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.white,
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today,
                    size: 20, color: Theme.of(context).colorScheme.onSurface),
                const SizedBox(width: 8),
                Text(
                  DateFormat('dd/MM/yyyy').format(date),
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAccountSelector(List<AccountGetResponse> accounts) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cuenta',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[400]!),
            borderRadius: BorderRadius.circular(12),
            color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.white,
          ),
          child: DropdownButtonFormField<int>(
            initialValue: _selectedAccountId,
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 12),
            ),
            icon: const Icon(Icons.arrow_drop_down),
            elevation: 2,
            isExpanded: true,
            validator: (value) {
              if (value == null) {
                return 'Por favor selecciona una cuenta';
              }
              return null;
            },
            onChanged: (int? newValue) {
              setState(() {
                _selectedAccountId = newValue;
              });
            },
            items: accounts
                .map<DropdownMenuItem<int>>((AccountGetResponse account) {
              // Generar un color basado en el ID de la cuenta para consistencia
              final colorValue = (account.id * 1000) % 0xFFFFFFFF;
              final accountColor = Color(0xFF000000 | colorValue);
              
              return DropdownMenuItem<int>(
                value: account.id,
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: accountColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        account.name,
                        style: const TextStyle(fontSize: 16),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySelector() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Categoría',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[400]!),
            borderRadius: BorderRadius.circular(12),
            color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.white,
          ),
          child: _isLoadingCategories
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(child: CircularProgressIndicator()),
                )
              : DropdownButtonFormField<int>(
                  initialValue: _selectedCategoryId,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                    prefixIcon: Icon(CupertinoIcons.tag),
                  ),
                  icon: const Icon(Icons.arrow_drop_down),
                  elevation: 2,
                  isExpanded: true,
                  hint: const Text('Selecciona una categoría'),
                  validator: (value) {
                    if (value == null) {
                      return 'Por favor selecciona una categoría';
                    }
                    return null;
                  },
                  onChanged: (int? newValue) {
                    setState(() {
                      _selectedCategoryId = newValue;
                    });
                  },
                  items: _categories
                      .map<DropdownMenuItem<int>>((Category category) {
                    return DropdownMenuItem<int>(
                      value: category.id,
                      child: Row(
                        children: [
                          Icon(
                            category.type == 'ingreso'
                                ? CupertinoIcons.arrow_down
                                : CupertinoIcons.arrow_up,
                            size: 20,
                            color: category.type == 'ingreso'
                                ? Colors.green
                                : Colors.red,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              category.name,
                              style: const TextStyle(fontSize: 16),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildNoAccountsMessage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.account_balance,
              size: 70,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No tienes cuentas disponibles',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Necesitas crear al menos una cuenta antes de poder crear un presupuesto.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                // Aquí podrías navegar a la pantalla de creación de cuentas
              },
              icon: const Icon(Icons.add),
              label: const Text('Crear una cuenta'),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Formateador para mostrar separadores de miles en el campo de monto
class _ThousandsSeparatorInputFormatter extends TextInputFormatter {
  static final NumberFormat _numberFormat = NumberFormat('#,###', 'es');

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Solo procesar si hay cambios en el texto
    if (oldValue.text == newValue.text) {
      return newValue;
    }

    // Eliminar separadores de miles
    final newValueText = newValue.text.replaceAll(',', '');

    // Verificar si es un número válido
    if (int.tryParse(newValueText) == null) {
      return oldValue;
    }

    // Formatear con separadores de miles
    final formattedValue = _numberFormat.format(int.parse(newValueText));

    return TextEditingValue(
      text: formattedValue,
      selection: TextSelection.collapsed(offset: formattedValue.length),
    );
  }
}
