import 'package:dio/dio.dart';
import 'package:sw2_grupal_movil/api/dio_client.dart';
import 'package:sw2_grupal_movil/models/CategoryModel.dart';

class CategoryService {
  final DioClient _dioClient = DioClient();

  /// Obtiene todas las categorías disponibles
  ///
  /// Retorna una lista de [Category] o lanza una excepción en caso de error
  Future<List<Category>> getCategories() async {
    try {
      final response = await _dioClient.get('categories');

      final List<dynamic> categoriesData = response.data;

      return categoriesData
          .map((data) => Category.fromJson(data))
          .toList();
    } on DioException catch (e) {
      // Manejo específico para errores de Dio
      if (e.response?.statusCode == 401) {
        throw 'No autorizado. Por favor inicia sesión nuevamente.';
      } else if (e.type == DioExceptionType.connectionTimeout) {
        throw 'Tiempo de conexión agotado. Verifica tu conexión a internet.';
      } else {
        throw 'Error al obtener categorías: ${e.message}';
      }
    } catch (e) {
      // Otros errores inesperados
      throw 'Error inesperado: $e';
    }
  }

  /// Crea una nueva categoría
  Future<Category> createCategory(String name, {String? type}) async {
    try {
      final data = <String, dynamic>{
        'name': name,
      };
      if (type != null) {
        data['type'] = type;
      }

      final response = await _dioClient.post('categories', data: data);
      return Category.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        throw 'Datos de categoría inválidos';
      } else if (e.response?.statusCode == 401) {
        throw 'No autorizado. Por favor inicia sesión nuevamente.';
      } else {
        throw 'Error al crear la categoría: ${e.message}';
      }
    } catch (e) {
      throw 'Error inesperado: $e';
    }
  }

  /// Actualiza una categoría existente
  Future<Category> updateCategory(int categoryId, String name, {String? type}) async {
    try {
      final data = <String, dynamic>{
        'name': name,
      };
      if (type != null) {
        data['type'] = type;
      }

      final response = await _dioClient.put('categories/$categoryId', data: data);
      return Category.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        throw 'Datos de categoría inválidos';
      } else if (e.response?.statusCode == 404) {
        throw 'Categoría no encontrada';
      } else if (e.response?.statusCode == 401) {
        throw 'No autorizado. Por favor inicia sesión nuevamente.';
      } else {
        throw 'Error al actualizar la categoría: ${e.message}';
      }
    } catch (e) {
      throw 'Error inesperado: $e';
    }
  }

  /// Elimina una categoría
  Future<void> deleteCategory(int categoryId) async {
    try {
      await _dioClient.delete('categories/$categoryId');
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw 'Categoría no encontrada';
      } else if (e.response?.statusCode == 401) {
        throw 'No autorizado. Por favor inicia sesión nuevamente.';
      } else {
        throw 'Error al eliminar la categoría: ${e.message}';
      }
    } catch (e) {
      throw 'Error inesperado: $e';
    }
  }
}

