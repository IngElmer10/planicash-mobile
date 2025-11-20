import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/transactionProvider.dart';
import '../../providers/accountProvider.dart';
import '../../models/transactionGetByMonth.dart';
import 'EditTransactionScreen.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  late int _selectedMonth;
  late int _selectedYear;
  final List<String> _months = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre'
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = now.month;
    _selectedYear = now.year;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchTransactions();
    });
  }

  void _fetchTransactions() {
    final accountProvider =
        Provider.of<AccountProvider>(context, listen: false);
    final selectedAccount = accountProvider.selectedAccount;
    if (selectedAccount == null) return;
    Provider.of<TransactionProvider>(context, listen: false)
        .fetchTransactionsByAccountAndDate(
            selectedAccount.id, _selectedMonth, _selectedYear);
  }

  void _onMonthChanged(String? newMonth) {
    if (newMonth != null) {
      setState(() {
        _selectedMonth = _months.indexOf(newMonth) + 1;
      });
      _fetchTransactions();
    }
  }

  void _onYearChanged(int? newYear) {
    if (newYear != null) {
      setState(() {
        _selectedYear = newYear;
      });
      _fetchTransactions();
    }
  }

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    final accountProvider = Provider.of<AccountProvider>(context);
    final years = List.generate(6, (i) => DateTime.now().year - 2 + i);

    final selectedAccount = accountProvider.selectedAccount;
    if (selectedAccount == null) {
      return const Center(
        child: Text('Selecciona una cuenta para ver las transacciones.'),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transacciones'),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            Scaffold.of(context).openDrawer();
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Selector de mes y año
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _months[_selectedMonth - 1],
                    decoration: InputDecoration(
                      labelText: 'Mes',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                    items: _months
                        .map((month) => DropdownMenuItem(
                              value: month,
                              child: Text(month),
                            ))
                        .toList(),
                    onChanged: _onMonthChanged,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _selectedYear,
                    decoration: InputDecoration(
                      labelText: 'Año',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                    items: years
                        .map((year) => DropdownMenuItem(
                              value: year,
                              child: Text(year.toString()),
                            ))
                        .toList(),
                    onChanged: _onYearChanged,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Builder(
                builder: (context) {
                  if (transactionProvider.isLoadingTransactionsByMonth) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (transactionProvider.errorTransactionsByMonth != null) {
                    return _buildError(
                        transactionProvider.errorTransactionsByMonth!);
                  }
                  final transactions = transactionProvider.transactionsByMonth;
                  if (transactions.isEmpty) {
                    return _buildEmpty();
                  }
                  
                  // Ordenar transacciones por fecha de creación (más reciente primero)
                  // Esto asegura que las últimas creadas aparezcan arriba sin importar el método
                  final sortedTransactions = [...transactions]..sort((a, b) {
                    return b.createdAt.compareTo(a.createdAt);
                  });
                  
                  return ListView.separated(
                    itemCount: sortedTransactions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final tx = sortedTransactions[index];
                      // Colores según tipo
                      Color color;
                      String prefix;
                      if (tx.type.toLowerCase() == 'expense' ||
                          tx.type.toLowerCase() == 'egreso') {
                        color = Colors.red;
                        prefix = '-';
                      } else if (tx.type.toLowerCase() == 'income' ||
                          tx.type.toLowerCase() == 'ingreso') {
                        color = Colors.green;
                        prefix = '+';
                      } else {
                        color = Colors.blue;
                        prefix = '';
                      }
                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: color.withOpacity(0.15),
                            child: Icon(
                              tx.type.toLowerCase() == 'income' ||
                                      tx.type.toLowerCase() == 'ingreso'
                                  ? Icons.arrow_downward
                                  : tx.type.toLowerCase() == 'expense' ||
                                          tx.type.toLowerCase() == 'egreso'
                                      ? Icons.arrow_upward
                                      : Icons.compare_arrows,
                              color: color,
                            ),
                          ),
                          title: Text(
                            tx.description,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${tx.category.name} • ${DateFormat('dd/MM/yyyy').format(tx.date)}',
                            style: const TextStyle(fontSize: 13),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$prefix ${tx.amount} S/',
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              PopupMenuButton<String>(
                                icon: const Icon(CupertinoIcons.ellipsis),
                                onSelected: (value) async {
                                  if (value == 'edit') {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => EditTransactionScreen(
                                          transaction: tx,
                                        ),
                                      ),
                                    );
                                    if (result == true) {
                                      _fetchTransactions();
                                    }
                                  } else if (value == 'delete') {
                                    _showDeleteConfirmation(context, tx);
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Row(
                                      children: [
                                        Icon(CupertinoIcons.pencil, size: 20),
                                        SizedBox(width: 8),
                                        Text('Editar'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(CupertinoIcons.delete, size: 20, color: Colors.red),
                                        SizedBox(width: 8),
                                        Text('Eliminar', style: TextStyle(color: Colors.red)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Colors.red[400], size: 48),
          const SizedBox(height: 12),
          const Text(
            'Error al cargar transacciones',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(error,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _fetchTransactions,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long, color: Colors.grey[400], size: 60),
          const SizedBox(height: 14),
          const Text(
            'No hay transacciones para este mes',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Text(
            'Cambia el mes o año para ver otras transacciones.',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, TransactionGetByMonth transaction) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar transacción'),
        content: Text('¿Estás seguro de que deseas eliminar esta transacción?\n\n${transaction.description}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              // Cerrar el diálogo de confirmación
              Navigator.pop(dialogContext);
              
              final transactionProvider =
                  Provider.of<TransactionProvider>(context, listen: false);
              final accountProvider =
                  Provider.of<AccountProvider>(context, listen: false);

              // Mostrar diálogo de carga y guardar su contexto
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (loadingContext) => const Center(
                  child: CircularProgressIndicator(),
                ),
              );

              try {
                final success = await transactionProvider.deleteTransaction(
                  transaction.id,
                  transaction.idAccount,
                  _selectedMonth,
                  _selectedYear,
                );

                if (success) {
                  // Refrescar el balance de la cuenta
                  await accountProvider.refreshAccounts();
                }

                // Cerrar el diálogo de carga usando el contexto original
                if (context.mounted) Navigator.of(context).pop();

                // Mostrar mensaje de resultado
                if (context.mounted) {
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.white),
                            SizedBox(width: 12),
                            Text('Transacción eliminada exitosamente'),
                          ],
                        ),
                        backgroundColor: Colors.green,
                        duration: Duration(seconds: 3),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.error, color: Colors.white),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text('Error: ${transactionProvider.errorMessage}'),
                            ),
                          ],
                        ),
                        backgroundColor: Colors.red,
                        duration: const Duration(seconds: 3),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                }
              } catch (e) {
                // Cerrar el diálogo de carga
                if (context.mounted) Navigator.pop(context);
                
                // Mostrar error
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          const Icon(Icons.error, color: Colors.white),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text('Error inesperado: $e'),
                          ),
                        ],
                      ),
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
