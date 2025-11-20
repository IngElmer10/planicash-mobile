import 'package:dio/dio.dart';
import 'package:sw2_grupal_movil/models/AuthRegisterModel.dart';
import '../api/dio_client.dart';
import '../models/AuthServiceModel.dart';

class AuthService {
  final DioClient _dioClient = DioClient();

  /// Realiza el proceso de login con las credenciales proporcionadas
  ///
  /// Recibe [email] y [password] y devuelve un [AuthResponse] con el usuario y token
  /// o lanza una excepción en caso de error
  Future<AuthResponse> login(String email, String password) async {
    try {
      final response = await _dioClient.post(
        'auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      // Manejo específico para errores de Dio
      if (e.response != null) {
        // El servidor respondió con un código de error
        if (e.response?.statusCode == 401) {
          throw 'Credenciales incorrectas';
        } else if (e.response?.statusCode == 404) {
          throw 'Usuario no encontrado';
        } else if (e.response?.statusCode == 500) {
          throw 'Error del servidor. Por favor, intenta más tarde';
        } else {
          final errorMsg = e.response?.data?['message'] ?? 
                          e.response?.data?['error'] ?? 
                          'Error del servidor (${e.response?.statusCode})';
          throw errorMsg;
        }
      } else {
        // Error de conexión (sin respuesta del servidor)
        if (e.type == DioExceptionType.connectionTimeout) {
          throw 'Tiempo de conexión agotado. Verifica tu conexión a internet';
        } else if (e.type == DioExceptionType.sendTimeout) {
          throw 'Tiempo de envío agotado. Verifica tu conexión a internet';
        } else if (e.type == DioExceptionType.receiveTimeout) {
          throw 'Tiempo de recepción agotado. Verifica tu conexión a internet';
        } else if (e.type == DioExceptionType.connectionError) {
          throw 'No se pudo conectar al servidor. Verifica que el backend esté corriendo y que la URL sea correcta';
        } else if (e.type == DioExceptionType.badCertificate) {
          throw 'Error de certificado SSL. Verifica la configuración del servidor';
        } else if (e.type == DioExceptionType.cancel) {
          throw 'La petición fue cancelada';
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

  /// Realiza el proceso de registro de un nuevo usuario
  ///
  /// Recibe [username], [email], [password] y devuelve un [AuthResponse] con el usuario y token
  /// o lanza una excepción en caso de error
  Future<AuthRegister> register(
      String username, String email, String password) async {
    try {
      final response = await _dioClient.post(
        'auth/register',
        data: {
          'username': username,
          'email': email,
          'password': password,
          'status': 'active'
        },
      );

      return AuthRegister.fromJson(response.data);
    } on DioException catch (e) {
      // Manejo específico para errores de Dio
      if (e.response != null) {
        // El servidor respondió con un código de error
        if (e.response?.statusCode == 400) {
          final errorMsg = e.response?.data?['message'] ?? 
                          e.response?.data?['error'] ?? 
                          'Datos de registro inválidos';
          throw errorMsg;
        } else if (e.response?.statusCode == 409) {
          throw 'El correo electrónico ya está registrado';
        } else if (e.response?.statusCode == 500) {
          throw 'Error del servidor. Por favor, intenta más tarde';
        } else {
          final errorMsg = e.response?.data?['message'] ?? 
                          e.response?.data?['error'] ?? 
                          'Error del servidor (${e.response?.statusCode})';
          throw errorMsg;
        }
      } else {
        // Error de conexión (sin respuesta del servidor)
        if (e.type == DioExceptionType.connectionTimeout) {
          throw 'Tiempo de conexión agotado. Verifica tu conexión a internet';
        } else if (e.type == DioExceptionType.sendTimeout) {
          throw 'Tiempo de envío agotado. Verifica tu conexión a internet';
        } else if (e.type == DioExceptionType.receiveTimeout) {
          throw 'Tiempo de recepción agotado. Verifica tu conexión a internet';
        } else if (e.type == DioExceptionType.connectionError) {
          throw 'No se pudo conectar al servidor. Verifica que el backend esté corriendo y que la URL sea correcta';
        } else if (e.type == DioExceptionType.badCertificate) {
          throw 'Error de certificado SSL. Verifica la configuración del servidor';
        } else if (e.type == DioExceptionType.cancel) {
          throw 'La petición fue cancelada';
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
}
