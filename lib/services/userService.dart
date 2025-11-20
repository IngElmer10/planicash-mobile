import 'package:dio/dio.dart';
import 'package:sw2_grupal_movil/api/dio_client.dart';

class UserService {
  final DioClient _dioClient = DioClient();

  /// Actualiza el perfil del usuario
  ///
  /// Recibe un mapa con los datos a actualizar:
  /// - nombre: String (opcional)
  /// - fotoPerfil: String (opcional, URL o path)
  /// - currentPassword: String (requerido si se cambia la contraseña)
  /// - newPassword: String (requerido si se cambia la contraseña)
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _dioClient.put('users/profile', data: data);
      return response.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw 'No autorizado. Por favor inicie sesión nuevamente.';
      } else if (e.response?.statusCode == 400) {
        final errorMessage = e.response?.data['message'] ?? 'Datos inválidos';
        throw errorMessage;
      } else if (e.response?.statusCode == 404) {
        throw 'Usuario no encontrado';
      } else {
        throw 'Error al actualizar el perfil: ${e.message}';
      }
    } catch (e) {
      throw 'Error inesperado: $e';
    }
  }

  /// Obtiene el perfil del usuario actual
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _dioClient.get('users/profile');
      return response.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw 'No autorizado. Por favor inicie sesión nuevamente.';
      } else if (e.response?.statusCode == 404) {
        throw 'Usuario no encontrado';
      } else {
        throw 'Error al obtener el perfil: ${e.message}';
      }
    } catch (e) {
      throw 'Error inesperado: $e';
    }
  }
}


