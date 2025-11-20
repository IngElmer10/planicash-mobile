import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:sw2_grupal_movil/screens/account/createAccountScreen.dart';
import 'package:sw2_grupal_movil/screens/account/EditAccountScreen.dart';
import 'package:sw2_grupal_movil/services/transactionService.dart';
import '../../providers/accountProvider.dart';
import '../../models/AccountGetModel.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

class AccountHomeScreen extends StatefulWidget {
  const AccountHomeScreen({super.key});

  @override
  State<AccountHomeScreen> createState() => _AccountHomeScreenState();
}

class _AccountHomeScreenState extends State<AccountHomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeInAnimation;
  AccountGetResponse? _selectedAccount;
  final _currencyFormat =
      NumberFormat.currency(locale: 'es_BO', symbol: 'Bs/. ', decimalDigits: 2);

  // Cache para evitar múltiples llamadas
  final Map<int, Map<String, dynamic>> _expensesCache = {};
  final Map<int, bool> _isLoadingExpenses = {};
  final Map<int, DateTime> _cacheTimestamps = {};

  @override
  void initState() {
    super.initState();

    // Configurar animaciones
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeInAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // Cargar datos solo si no hay cuenta seleccionada
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final accountProvider = Provider.of<AccountProvider>(context, listen: false);
      // Solo cargar si no hay cuentas o no hay selección
      if (accountProvider.accounts.isEmpty || _selectedAccount == null) {
        _loadData();
      } else {
        // Sincronizar con la cuenta ya seleccionada en el provider
        if (accountProvider.selectedAccount != null) {
          setState(() {
            _selectedAccount = accountProvider.selectedAccount;
          });
          _animationController.forward();
        }
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _expensesCache.clear();
    _cacheTimestamps.clear();
    _isLoadingExpenses.clear();
    super.dispose();
  }

  Future<void> _loadData() async {
    final accountProvider =
        Provider.of<AccountProvider>(context, listen: false);
    await accountProvider.fetchAccounts();

    // Si hay cuentas y NO hay una seleccionada, seleccionar la primera
    if (accountProvider.accounts.isNotEmpty && mounted && _selectedAccount == null) {
      setState(() {
        _selectedAccount = accountProvider.accounts.first;
        accountProvider.selectAccount(_selectedAccount!.id);
      });
      _animationController.forward();
    } else if (accountProvider.accounts.isNotEmpty && _selectedAccount != null) {
      // Mantener la cuenta seleccionada si aún existe
      final stillExists = accountProvider.accounts.any((acc) => acc.id == _selectedAccount!.id);
      if (!stillExists && mounted) {
        setState(() {
          _selectedAccount = accountProvider.accounts.first;
          accountProvider.selectAccount(_selectedAccount!.id);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountProvider = Provider.of<AccountProvider>(context);
    final hasAccounts = accountProvider.accounts.isNotEmpty;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF2E2E2E) : Colors.grey[50],
      appBar: AppBar(
        title: Text(hasAccounts ? 'Mis Cuentas' : 'Cuentas'),
        elevation: 0,
        leading: Builder(
          builder: (context) {
            // Buscar el Scaffold más externo (NavigatorBar) que tiene el drawer
            final scaffoldState = Scaffold.maybeOf(context);
            // Verificar si hay un drawer disponible
            if (scaffoldState != null && scaffoldState.hasDrawer) {
              return IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () {
                  scaffoldState.openDrawer();
                },
                tooltip: 'Menú',
              );
            }
            return const SizedBox.shrink();
          },
        ),
        actions: [
          IconButton(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      floatingActionButton: Builder(
        builder: (context) {
          final isDarkMode = Theme.of(context).brightness == Brightness.dark;
          
          return FloatingActionButton(
            onPressed: () => _navigateToAccountCreate(),
            tooltip: 'Crear nueva cuenta',
            backgroundColor: isDarkMode ? Colors.black : null, // Negro en dark mode
            foregroundColor: Colors.white, // Icono blanco siempre
            child: const Icon(Icons.add),
          );
        },
      ),
      body: Consumer<AccountProvider>(
        builder: (context, accountProvider, child) {
          if (accountProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (accountProvider.errorMessage != null) {
            return _buildErrorWidget(accountProvider.errorMessage!);
          }

          if (accountProvider.accounts.isEmpty) {
            return _buildEmptyAccountsWidget();
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Lista horizontal de cuentas
              _buildAccountsList(accountProvider),

              // Mostrar el detalle de la cuenta seleccionada
              if (_selectedAccount != null)
                Expanded(
                  child: FadeTransition(
                    opacity: _fadeInAnimation,
                    child: _buildAccountDetail(accountProvider),
                  ),
                )
              else
                const Expanded(
                  child: Center(
                    child: Text('Selecciona una cuenta'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _navigateToAccountCreate() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AccountCreateScreen()),
    );

    if (result == true) {
      _loadData();
    }
  }

  Widget _buildAccountsList(AccountProvider accountProvider) {
    if (accountProvider.accounts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      height: 110,
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: accountProvider.accounts.length,
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        itemBuilder: (context, index) {
          final account = accountProvider.accounts[index];
          final isSelected = _selectedAccount?.id == account.id;

          final isDarkMode = Theme.of(context).brightness == Brightness.dark;
          
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedAccount = account;
                accountProvider.selectAccount(account.id);
                // No limpiar cache - se reutilizará si existe
              });
            },
            child: Container(
              width: 180,
              margin: const EdgeInsets.only(right: 12.0),
              decoration: BoxDecoration(
                color: isSelected
                    ? Theme.of(context).primaryColor.withOpacity(0.9)
                    : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: isSelected && isDarkMode
                    ? Border.all(color: const Color.fromARGB(255, 153, 153, 153), width: 2)
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          account.name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : Colors.black87,
                            fontSize: 14,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? Colors.green
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatBalance(account.balance),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? Colors.white
                          : Theme.of(context).primaryColor,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAccountDetail(AccountProvider accountProvider) {
    final accountId = _selectedAccount?.id;
    if (accountId == null) {
      return const Center(
        child: Text('Selecciona una cuenta'),
      );
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tarjeta principal con balance y gráfico
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                      // Encabezado
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedAccount!.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Balance disponible',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _selectedAccount!.isActive
                                      ? Colors.green.withOpacity(0.1)
                                      : Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: _selectedAccount!.isActive
                                        ? Colors.green.withOpacity(0.3)
                                        : Colors.red.withOpacity(0.3),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _selectedAccount!.isActive
                                          ? CupertinoIcons.checkmark_seal_fill
                                          : CupertinoIcons.xmark_seal_fill,
                                      size: 16,
                                      color: _selectedAccount!.isActive
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _selectedAccount!.isActive
                                          ? 'Activa'
                                          : 'Inactiva',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: _selectedAccount!.isActive
                                            ? Colors.green
                                            : Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                icon: const Icon(Icons.more_vert),
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _navigateToAccountEdit(_selectedAccount!);
                                  } else if (value == 'delete') {
                                    _showDeleteAccountConfirmation(
                                        context, _selectedAccount!);
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Row(
                                      children: [
                                        Icon(Icons.edit, size: 20),
                                        SizedBox(width: 8),
                                        Text('Editar'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete,
                                            size: 20, color: Colors.red),
                                        SizedBox(width: 8),
                                        Text('Eliminar',
                                            style: TextStyle(color: Colors.red)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Balance destacado (más compacto)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Theme.of(context).primaryColor,
                              Theme.of(context).primaryColor.withOpacity(0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Balance disponible',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              _formatBalance(_selectedAccount!.balance),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Gráfico de pastel de gastos por categoría
                      FutureBuilder<Map<String, dynamic>>(
                        key: ValueKey('expenses_$accountId'),
                        future: _loadExpensesByCategory(accountId),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Card(
                              child: Padding(
                                padding: EdgeInsets.all(24.0),
                                child: Center(child: CircularProgressIndicator()),
                              ),
                            );
                          }

                          if (snapshot.hasError || !snapshot.hasData) {
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: Column(
                                  children: [
                                    Icon(
                                      CupertinoIcons.chart_pie,
                                      size: 50,
                                      color: Colors.grey[400],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'No hay datos para mostrar',
                                      style: TextStyle(color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          final data = snapshot.data!;
                          final categorySummary = data['categorySummary'] as List<dynamic>? ?? [];

                          if (categorySummary.isEmpty) {
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: Column(
                                  children: [
                                    Icon(
                                      CupertinoIcons.chart_pie,
                                      size: 50,
                                      color: Colors.grey[400],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'No hay gastos registrados',
                                      style: TextStyle(color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          return _ExpensesPieChartWidget(
                            categorySummary: categorySummary,
                            getCategoryColor: _getCategoryColor,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value,
      {required IconData icon, Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color ?? Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: color,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }


  Future<Map<String, dynamic>> _loadExpensesByCategory(int accountId) async {
    // Si ya se está cargando, esperar y retornar cuando esté listo
    if (_isLoadingExpenses[accountId] == true) {
      print('Already loading account $accountId, waiting...');
      await Future.delayed(const Duration(milliseconds: 100));
      return _expensesCache[accountId] ?? {};
    }

    // Verificar cache de datos (válido por 30 segundos)
    final cacheTimestamp = _cacheTimestamps[accountId];
    if (_expensesCache.containsKey(accountId) &&
        cacheTimestamp != null &&
        DateTime.now().difference(cacheTimestamp) < const Duration(seconds: 30)) {
      print('Using cached data for account $accountId');
      return _expensesCache[accountId]!;
    }

    // Marcar como cargando
    _isLoadingExpenses[accountId] = true;
    print('Loading expenses for account $accountId');

    try {
      final now = DateTime.now();
      final startDate = DateTime(now.year, now.month, 1);
      final endDate = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

      final transactionService = TransactionService();
      final result = await transactionService.getTransactionsSummary(
        idAccount: accountId,
        startDate: startDate,
        endDate: endDate,
      );

      // Guardar en cache de datos
      _expensesCache[accountId] = result;
      _cacheTimestamps[accountId] = DateTime.now();

      print('Loaded expenses for account $accountId successfully');
      return result;
    } catch (e) {
      print('Error loading expenses for account $accountId: $e');
      return {};
    } finally {
      _isLoadingExpenses[accountId] = false;
    }
  }


  Color _getCategoryColor(int categoryId) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      const Color(0xFF1565C0), // Azul marino en lugar de purple
      Colors.red,
      Colors.teal,
      Colors.pink,
      Colors.amber,
      Colors.indigo,
      Colors.cyan,
    ];
    return colors[categoryId % colors.length];
  }

  String _formatBalance(String balance) {
    try {
      final numericBalance = double.parse(balance);
      return _currencyFormat.format(numericBalance);
    } catch (e) {
      return balance;
    }
  }

  Widget _buildEmptyAccountsWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            CupertinoIcons.creditcard,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No tienes cuentas creadas',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Crea tu primera cuenta para empezar a gestionar tus finanzas',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _navigateToAccountCreate,
            icon: const Icon(Icons.add),
            label: const Text('Crear cuenta'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.red[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Error al cargar cuentas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToAccountEdit(AccountGetResponse account) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditAccountScreen(account: account),
      ),
    );

    if (result == true) {
      _loadData();
    }
  }

  void _showDeleteAccountConfirmation(
      BuildContext context, AccountGetResponse account) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar cuenta'),
        content: Text(
            '¿Estás seguro de que deseas eliminar la cuenta "${account.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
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
                await accountProvider.deleteAccount(account.id);

                if (context.mounted) Navigator.pop(context);

                // Si era la cuenta seleccionada, limpiar la selección
                if (_selectedAccount?.id == account.id) {
                  setState(() {
                    _selectedAccount = null;
                  });
                }

                // Recargar cuentas
                await _loadData();

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Cuenta eliminada exitosamente'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) Navigator.pop(context);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

// Widget simplificado para mostrar el gráfico de gastos
class _ExpensesPieChartWidget extends StatelessWidget {
  final List<dynamic> categorySummary;
  final Color Function(int) getCategoryColor;

  const _ExpensesPieChartWidget({
    required this.categorySummary,
    required this.getCategoryColor,
  });

  @override
  Widget build(BuildContext context) {
    // Validar que las secciones del gráfico sean válidas
    final validSections = _buildPieChartSections();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Gastos por categoría',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        // Gráfico centrado
        Center(
          child: SizedBox(
            height: 200,
            width: 200,
            child: PieChart(
              PieChartData(
                sections: validSections,
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                startDegreeOffset: -90,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Lista de categorías con porcentaje y monto
        ...categorySummary.map<Widget>((item) {
          final categoryName = item['categoryName'] as String;

          // Convertir valores de forma segura
          final totalValue = item['total'];
          double total = 0.0;
          if (totalValue is num) {
            total = totalValue.toDouble();
          } else if (totalValue is String) {
            total = double.tryParse(totalValue) ?? 0.0;
          }

          final percentageValue = item['percentage'];
          double percentage = 0.0;
          if (percentageValue is num) {
            percentage = percentageValue.toDouble();
          } else if (percentageValue is String) {
            percentage = double.tryParse(percentageValue) ?? 0.0;
          }

          final color = getCategoryColor(item['categoryId'] as int);

          final isDarkMode = Theme.of(context).brightness == Brightness.dark;
          
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDarkMode ? const Color(0xFF2E2E2E) : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDarkMode ? const Color(0xFF424242) : Colors.grey.shade200,
              ),
            ),
            child: Row(
              children: [
                // Icono de color
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Nombre de categoría
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        categoryName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${percentage.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                // Monto total
                Text(
                  'Bs/. ${total.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  List<PieChartSectionData> _buildPieChartSections() {
    return categorySummary.map((item) {
      // Obtener el ID de la categoría
      final categoryId = item['categoryId'] as int;
      
      // Usar la misma función para obtener el color (fuente única de verdad)
      final color = getCategoryColor(categoryId);
      
      // Convertir a número de forma segura
      final totalValue = item['total'];
      double value = 0.0;
      if (totalValue is num) {
        value = totalValue.toDouble();
      } else if (totalValue is String) {
        value = double.tryParse(totalValue) ?? 0.0;
      }

      return PieChartSectionData(
        value: value,
        title: '',
        color: color,
        radius: 60,
        showTitle: false,
      );
    }).toList();
  }
}
