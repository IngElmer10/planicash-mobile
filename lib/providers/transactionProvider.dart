import 'package:flutter/material.dart';
import 'package:sw2_grupal_movil/models/transactionGetByMonth.dart';
import '../main.dart';
import '../models/transacctionCreateModel.dart';
import '../services/transactionService.dart';

class TransactionProvider extends SafeChangeNotifier {
  final TransactionService _transactionService = TransactionService();

  TransactionCreateResponse? _lastTransaction;
  bool _isProcessing = false;
  String? _errorMessage;

  // Getters
  TransactionCreateResponse? get lastTransaction => _lastTransaction;
  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;
  bool get hasTransaction => _lastTransaction != null;

// Estado para transacciones por mes
  List<TransactionGetByMonth> _transactionsByMonth = [];
  bool _isLoadingTransactionsByMonth = false;
  String? _errorTransactionsByMonth;

  List<TransactionGetByMonth> get transactionsByMonth => _transactionsByMonth;
  bool get isLoadingTransactionsByMonth => _isLoadingTransactionsByMonth;
  String? get errorTransactionsByMonth => _errorTransactionsByMonth;

  /// Procesa una transacción utilizando IA a partir de un texto
  Future<bool> processTransactionWithAI(String text, int accountId) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _lastTransaction =
          await _transactionService.processTransactionWithAI(text, accountId);

      _isProcessing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isProcessing = false;
      // Extraer solo el mensaje de error sin los detalles técnicos
      String errorMsg = e.toString();
      // Remover prefijos como "Exception: " o "Error: "
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      } else if (errorMsg.startsWith('Error: ')) {
        errorMsg = errorMsg.substring(7);
      }
      // Si el mensaje es muy largo o contiene información técnica, usar un mensaje genérico
      if (errorMsg.length > 200 || errorMsg.contains('RequestOptions.validateStatus')) {
        errorMsg = 'Error al procesar la transacción. Por favor, intenta con un formato más claro, por ejemplo: "Gasté 50 bs en comida".';
      }
      _errorMessage = errorMsg;
      notifyListeners();
      return false;
    }
  }

  /// Limpia el estado de la última transacción
  void clearLastTransaction() {
    _lastTransaction = null;
    notifyListeners();
  }

  /// Limpia el estado de error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Obtiene el tipo de transacción en español
  String getTransactionTypeInSpanish(String type) {
    switch (type.toLowerCase()) {
      case 'income':
        return 'Ingreso';
      case 'expense':
        return 'Gasto';
      case 'transfer':
        return 'Transferencia';
      default:
        return type;
    }
  }

  /// Obtiene el color asociado al tipo de transacción
  Color getTransactionColor(String type) {
    switch (type.toLowerCase()) {
      case 'income':
        return Colors.green;
      case 'expense':
        return Colors.red;
      case 'transfer':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  /// Formatea el monto para mostrar + o - según el tipo de transacción
  String formatAmount(int amount, String type) {
    final prefix = type.toLowerCase() == 'income' ? '+' : '-';
    return '$prefix $amount';
  }

  /// Crea una transacción manualmente
  Future<bool> createTransactionManual({
    required int accountId,
    required double amount,
    required String description,
    required DateTime date,
    required String type,
    required int categoryId,
  }) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _lastTransaction = await _transactionService.createTransactionManual(
        accountId: accountId,
        amount: amount,
        description: description,
        date: date,
        type: type,
        categoryId: categoryId,
      );

      _isProcessing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isProcessing = false;
      // Extraer solo el mensaje de error sin los detalles técnicos
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      } else if (errorMsg.startsWith('Error: ')) {
        errorMsg = errorMsg.substring(7);
      }
      if (errorMsg.length > 200 || errorMsg.contains('RequestOptions.validateStatus')) {
        errorMsg = 'Error al crear la transacción. Por favor, verifica los datos e intenta de nuevo.';
      }
      _errorMessage = errorMsg;
      notifyListeners();
      return false;
    }
  }

  /// Obtiene las transacciones de una cuenta en un mes y año determinado
  Future<void> fetchTransactionsByAccountAndDate(
      int accountId, int month, int year) async {
    _isLoadingTransactionsByMonth = true;
    _errorTransactionsByMonth = null;
    notifyListeners();

    try {
      _transactionsByMonth = await _transactionService
          .getTransactionsByAccountAndDate(accountId, month, year);
    } catch (e) {
      _errorTransactionsByMonth = e.toString();
      _transactionsByMonth = [];
    }

    _isLoadingTransactionsByMonth = false;
    notifyListeners();
  }

  /// Actualiza una transacción existente
  Future<bool> updateTransaction({
    required int transactionId,
    required int accountId,
    required double amount,
    required String description,
    required DateTime date,
    required String type,
    required int categoryId,
  }) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _lastTransaction = await _transactionService.updateTransaction(
        transactionId: transactionId,
        accountId: accountId,
        amount: amount,
        description: description,
        date: date,
        type: type,
        categoryId: categoryId,
      );

      // Actualizar en la lista local si existe
      final index = _transactionsByMonth.indexWhere((t) => t.id == transactionId);
      if (index != -1) {
        // Recargar las transacciones para obtener los datos actualizados
        await fetchTransactionsByAccountAndDate(
          accountId,
          date.month,
          date.year,
        );
      }

      _isProcessing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isProcessing = false;
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      } else if (errorMsg.startsWith('Error: ')) {
        errorMsg = errorMsg.substring(7);
      }
      _errorMessage = errorMsg;
      notifyListeners();
      return false;
    }
  }

  /// Elimina una transacción
  Future<bool> deleteTransaction(int transactionId, int accountId, int month, int year) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _transactionService.deleteTransaction(transactionId);

      // Remover de la lista local
      _transactionsByMonth.removeWhere((t) => t.id == transactionId);

      _isProcessing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isProcessing = false;
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      } else if (errorMsg.startsWith('Error: ')) {
        errorMsg = errorMsg.substring(7);
      }
      _errorMessage = errorMsg;
      notifyListeners();
      return false;
    }
  }
}
