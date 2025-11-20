import 'package:dio/dio.dart';
import 'package:sw2_grupal_movil/models/transactionGetByMonth.dart';
import '../api/dio_client.dart';
import '../models/transacctionCreateModel.dart';

class TransactionService {
  final DioClient _dioClient = DioClient();

  /// Procesa una transacción utilizando IA para analizar el texto
  ///
  /// Recibe [text] con la descripción de la transacción y [accountId] de la cuenta asociada
  /// Retorna un [TransactionCreateResponse] con los detalles de la transacción creada
  Future<TransactionCreateResponse> processTransactionWithAI(
      String text, int accountId) async {
    try {
      // Prepara el body con los datos requeridos
      final data = {"text": text, "accountId": accountId};

      // Realiza la petición POST
      final response = await _dioClient.post(
        'ai/process-transaction',
        data: data,
      );

      // Maneja la respuesta directamente como un objeto Dart
      return TransactionCreateResponse.fromJson(response.data);
    } on DioException catch (e) {
      // Manejo específico para errores de Dio
      if (e.response != null) {
        // El servidor respondió con un código de error
        if (e.response?.statusCode == 400) {
          final errorMsg = e.response?.data?['message'] ?? 
                          e.response?.data?['error'] ?? 
                          'La IA no pudo procesar el texto. Intenta con una descripción más clara.';
          throw errorMsg;
        } else if (e.response?.statusCode == 401) {
          throw 'No autorizado. Por favor inicia sesión nuevamente.';
        } else if (e.response?.statusCode == 404) {
          throw 'Cuenta no encontrada.';
        } else if (e.response?.statusCode == 500) {
          // Error del servidor - intentar obtener mensaje del servidor
          final errorMsg = e.response?.data?['message'] ?? 
                          e.response?.data?['error'] ?? 
                          'Error del servidor al procesar la transacción. Por favor, intenta de nuevo o verifica que el texto sea claro (ej: "Gasté 50 bs en comida").';
          throw errorMsg;
        } else {
          final errorMsg = e.response?.data?['message'] ?? 
                          e.response?.data?['error'] ?? 
                          'Error al procesar la transacción (${e.response?.statusCode})';
          throw errorMsg;
        }
      } else {
        // Error de conexión (sin respuesta del servidor)
        if (e.type == DioExceptionType.connectionTimeout) {
          throw 'Tiempo de conexión agotado. Verifica tu conexión a internet.';
        } else if (e.type == DioExceptionType.sendTimeout) {
          throw 'Tiempo de envío agotado. Verifica tu conexión a internet.';
        } else if (e.type == DioExceptionType.receiveTimeout) {
          throw 'Tiempo de recepción agotado. Verifica tu conexión a internet.';
        } else if (e.type == DioExceptionType.connectionError) {
          throw 'No se pudo conectar al servidor. Verifica que el backend esté corriendo.';
        } else {
          throw 'Error de conexión: ${e.message ?? 'No se pudo conectar al servidor'}';
        }
      }
    } catch (e) {
      // Otros errores inesperados
      if (e is String) {
        rethrow;
      }
      throw 'Error inesperado: $e';
    }
  }

  /// Crea una transacción manualmente
  ///
  /// Recibe los datos de la transacción y retorna un [TransactionCreateResponse]
  /// o lanza una excepción en caso de error
  Future<TransactionCreateResponse> createTransactionManual({
    required int accountId,
    required double amount,
    required String description,
    required DateTime date,
    required String type, // 'ingreso' o 'egreso'
    required int categoryId,
  }) async {
    try {
      final data = {
        'idAccount': accountId,
        'amount': amount,
        'description': description,
        'date': date.toIso8601String(),
        'type': type,
        'idCategory': categoryId,
      };

      final response = await _dioClient.post(
        'transactions',
        data: data,
      );

      return TransactionCreateResponse.fromJson(response.data);
    } on DioException catch (e) {
      // Manejo específico para errores de Dio
      if (e.response != null) {
        if (e.response?.statusCode == 400) {
          final errorMsg = e.response?.data?['message'] ?? 
                          e.response?.data?['error'] ?? 
                          'Datos de transacción inválidos.';
          throw errorMsg;
        } else if (e.response?.statusCode == 401) {
          throw 'No autorizado. Por favor inicia sesión nuevamente.';
        } else if (e.response?.statusCode == 403) {
          throw 'No tienes permisos para crear transacciones en esta cuenta.';
        } else if (e.response?.statusCode == 500) {
          throw 'Error del servidor. Por favor, intenta más tarde.';
        } else {
          final errorMsg = e.response?.data?['message'] ?? 
                          e.response?.data?['error'] ?? 
                          'Error al crear la transacción (${e.response?.statusCode})';
          throw errorMsg;
        }
      } else {
        // Error de conexión
        if (e.type == DioExceptionType.connectionTimeout) {
          throw 'Tiempo de conexión agotado. Verifica tu conexión a internet.';
        } else if (e.type == DioExceptionType.connectionError) {
          throw 'No se pudo conectar al servidor. Verifica que el backend esté corriendo.';
        } else {
          throw 'Error de conexión: ${e.message ?? 'No se pudo conectar al servidor'}';
        }
      }
    } catch (e) {
      if (e is String) {
        rethrow;
      }
      throw 'Error inesperado: $e';
    }
  }

  //Metodo para Obtener transacciones de una cuenta en un mes y año determinado
  Future<List<TransactionGetByMonth>> getTransactionsByAccountAndDate(
      int accountId, int month, int year) async {
    try {
      final response = await _dioClient.get(
        'transactions',
        queryParameters: {
          'idAccount': accountId,
          'month': month,
          'year': year,
        },
      );

      // Mapea la respuesta a una lista de objetos TransactionCreateResponse
      return (response.data as List)
          .map((item) => TransactionGetByMonth.fromJson(item))
          .toList();
    } on DioException catch (e) {
      // Manejo de errores específico para Dio
      throw 'Error al obtener transacciones: ${e.message}';
    } catch (e) {
      // Otros errores inesperados
      throw 'Error inesperado: $e';
    }
  }

  /// Actualiza una transacción existente
  Future<TransactionCreateResponse> updateTransaction({
    required int transactionId,
    required int accountId,
    required double amount,
    required String description,
    required DateTime date,
    required String type,
    required int categoryId,
  }) async {
    try {
      final data = {
        'idAccount': accountId,
        'amount': amount,
        'description': description,
        'date': date.toIso8601String(),
        'type': type,
        'idCategory': categoryId,
      };

      final response = await _dioClient.put(
        'transactions/$transactionId',
        data: data,
      );

      return TransactionCreateResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        final errorMsg = e.response?.data?['message'] ?? 
                        e.response?.data?['error'] ?? 
                        'Datos de transacción inválidos.';
        throw errorMsg;
      } else if (e.response?.statusCode == 401) {
        throw 'No autorizado. Por favor inicia sesión nuevamente.';
      } else if (e.response?.statusCode == 403) {
        throw 'No tienes permisos para modificar esta transacción.';
      } else if (e.response?.statusCode == 404) {
        throw 'Transacción no encontrada.';
      } else {
        throw 'Error al actualizar la transacción: ${e.message}';
      }
    } catch (e) {
      if (e is String) {
        rethrow;
      }
      throw 'Error inesperado: $e';
    }
  }

  /// Elimina una transacción
  Future<void> deleteTransaction(int transactionId) async {
    try {
      await _dioClient.delete('transactions/$transactionId');
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw 'Transacción no encontrada.';
      } else if (e.response?.statusCode == 401) {
        throw 'No autorizado. Por favor inicia sesión nuevamente.';
      } else if (e.response?.statusCode == 403) {
        throw 'No tienes permisos para eliminar esta transacción.';
      } else {
        throw 'Error al eliminar la transacción: ${e.message}';
      }
    } catch (e) {
      if (e is String) {
        rethrow;
      }
      throw 'Error inesperado: $e';
    }
  }

  /// Obtiene el resumen de transacciones por categoría
  Future<Map<String, dynamic>> getTransactionsSummary({
    required int idAccount,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await _dioClient.get(
        'transactions/summary',
        queryParameters: {
          'idAccount': idAccount,
          'startDate': startDate.toIso8601String(),
          'endDate': endDate.toIso8601String(),
        },
      );

      return response.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw 'No autorizado. Por favor inicia sesión nuevamente.';
      } else if (e.response?.statusCode == 403) {
        throw 'No tienes permisos para ver este resumen.';
      } else {
        throw 'Error al obtener el resumen: ${e.message}';
      }
    } catch (e) {
      throw 'Error inesperado: $e';
    }
  }
}
