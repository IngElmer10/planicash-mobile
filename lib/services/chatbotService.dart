import 'package:dio/dio.dart';
import 'package:sw2_grupal_movil/api/dio_client.dart';
import 'package:sw2_grupal_movil/models/ChatbotResponseModel.dart';

class ChatbotService {
  final DioClient _dioClient = DioClient();

  /// Envía un mensaje al chatbot y obtiene una respuesta
  ///
  /// Recibe [message] con el mensaje del usuario
  /// Opcionalmente recibe [systemPrompt] para personalizar el comportamiento del chatbot
  /// Retorna un [ChatbotResponse] con la respuesta del chatbot
  Future<ChatbotResponse> sendMessage(
    String message, {
    String? systemPrompt,
  }) async {
    try {
      final data = <String, dynamic>{
        'message': message,
      };

      if (systemPrompt != null) {
        data['systemPrompt'] = systemPrompt;
      }

      // El endpoint del chatbot es público, no requiere autenticación
      // Por lo tanto, usamos options para deshabilitar el interceptor de auth si es necesario
      final response = await _dioClient.post(
        'ai/chatbot',
        data: data,
        options: Options(
          // No requerimos autenticación para este endpoint
          validateStatus: (status) => status! < 500,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ChatbotResponse.fromJson(response.data);
      } else {
        throw 'Error al obtener respuesta del chatbot: ${response.statusCode}';
      }
    } on DioException catch (e) {
      // Manejo específico para errores de Dio
      if (e.response?.statusCode == 400) {
        throw 'El mensaje no pudo ser procesado. Intenta reformular tu pregunta.';
      } else if (e.type == DioExceptionType.connectionTimeout) {
        throw 'Tiempo de conexión agotado. Verifica tu conexión a internet.';
      } else if (e.type == DioExceptionType.connectionError) {
        throw 'Error de conexión. Verifica que el servidor esté disponible.';
      } else {
        throw 'Error al comunicarse con el chatbot: ${e.message}';
      }
    } catch (e) {
      // Otros errores inesperados
      throw 'Error inesperado: $e';
    }
  }
}

