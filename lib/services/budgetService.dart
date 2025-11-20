import 'package:dio/dio.dart';
import 'package:sw2_grupal_movil/api/dio_client.dart';
import 'package:sw2_grupal_movil/models/BudgetActiveModel.dart';
import 'package:sw2_grupal_movil/models/BudgetProgressGet.dart';

class BudgetService {
  final DioClient _dioClient = DioClient();

  /// Crea un nuevo presupuesto
  Future<Map<String, dynamic>> createBudget({
    required int amount,
    required String description,
    required DateTime startDate,
    required DateTime endDate,
    required int idAccount,
    required int idCategory,
  }) async {
    try {
      final response = await _dioClient.post(
        'budgets',
        data: {
          'amount': amount,
          'description': description,
          'start_date': startDate.toIso8601String(),
          'end_date': endDate.toIso8601String(),
          'idAccount': idAccount,
          'idCategory': idCategory,
        },
      );

      return response.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw 'No autorizado. Por favor inicie sesión nuevamente.';
      } else if (e.response?.statusCode == 400) {
        throw 'Datos inválidos: ${e.response?.data['message'] ?? e.message}';
      } else {
        throw 'Error al crear el presupuesto: ${e.message}';
      }
    } catch (e) {
      throw 'Error inesperado: $e';
    }
  }

  /// Obtiene los presupuestos activos del usuario
  Future<List<BudgetActiveGet>> getActiveBudgets() async {
    try {
      final response = await _dioClient.get('budgets/active');

      // Debug: imprimir respuesta del backend
      print('Backend response (budgets/active): ${response.data}');
      print('Response type: ${response.data.runtimeType}');
      print('Is List: ${response.data is List}');

      if (response.data == null) {
        print('Response data is null');
        return [];
      }

      if (response.data is List) {
        final list = response.data as List;
        print('List length: ${list.length}');
        if (list.isEmpty) {
          return [];
        }
        final budgets = list
            .map((json) => BudgetActiveGet.fromJson(json))
            .toList();
        print('Parsed budgets count: ${budgets.length}');
        return budgets;
      } else {
        // Si la respuesta no es una lista, devuelve una lista vacía
        print('Response is not a List, type: ${response.data.runtimeType}');
        return [];
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        // Si no hay presupuestos activos, devolvemos una lista vacía
        return [];
      } else if (e.response?.statusCode == 401) {
        throw 'No autorizado. Por favor inicie sesión nuevamente.';
      } else if (e.response?.statusCode == 500) {
        throw 'Error del servidor al obtener presupuestos. Por favor intenta más tarde.';
      } else {
        throw 'Error al obtener presupuestos activos: ${e.response?.data?['message'] ?? e.message ?? 'Error desconocido'}';
      }
    } catch (e) {
      throw 'Error inesperado: $e';
    }
  }

  /// Obtiene el progreso de un presupuesto específico
  Future<BudgetProgressGet> getBudgetProgress(int budgetId) async {
    try {
      final response = await _dioClient.get('budgets/$budgetId/progress');
      return BudgetProgressGet.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw 'Presupuesto no encontrado.';
      } else if (e.response?.statusCode == 401) {
        throw 'No autorizado. Por favor inicie sesión nuevamente.';
      } else {
        throw 'Error al obtener el progreso del presupuesto: ${e.message}';
      }
    } catch (e) {
      throw 'Error inesperado: $e';
    }
  }

  /// Elimina un presupuesto
  Future<void> deleteBudget(int budgetId) async {
    try {
      await _dioClient.delete('budgets/$budgetId');
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw 'Presupuesto no encontrado.';
      } else if (e.response?.statusCode == 401) {
        throw 'No autorizado. Por favor inicie sesión nuevamente.';
      } else if (e.response?.statusCode == 403) {
        throw 'No tienes permiso para eliminar este presupuesto.';
      } else {
        throw 'Error al eliminar el presupuesto: ${e.message}';
      }
    } catch (e) {
      throw 'Error inesperado: $e';
    }
  }
}
