import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:sw2_grupal_movil/models/MyPlanGetModel.dart';
import 'package:sw2_grupal_movil/models/PlansGetModel.dart';
import '../api/dio_client.dart';

class StripeService {
  final DioClient _dioClient = DioClient();

  /// Obtiene la lista de planes disponibles
  Future<List<PlansGetResponse>> getPlans() async {
    try {
      print('📡 Solicitando planes al backend...');
      final response = await _dioClient.get('plans');
      print('✅ Respuesta recibida: ${response.statusCode}');
      print('📦 Datos: ${response.data}');
      
      if (response.data == null) {
        print('⚠️ La respuesta es null');
        return [];
      }
      
      if (response.data is! List) {
        print('⚠️ La respuesta no es una lista: ${response.data.runtimeType}');
        return [];
      }
      
      final plans = (response.data as List)
          .map((json) => PlansGetResponse.fromJson(json))
          .toList();
      
      print('✅ ${plans.length} planes obtenidos');
      return plans;
    } on DioException catch (e) {
      print('❌ Error DioException: ${e.message}');
      print('❌ Response: ${e.response?.data}');
      final errorMessage = _handleDioError(e);
      throw 'Error al obtener los planes: $errorMessage';
    } catch (e) {
      print('❌ Error inesperado: $e');
      throw 'Error inesperado al obtener planes: ${e.toString()}';
    }
  }

  /// Crea un PaymentIntent en el backend y procesa el pago nativamente
  Future<Map<String, dynamic>> processNativePayment({
    required int userId,
    required int planId,
    bool isAnnual = false,
  }) async {
    try {
      // 1. Crear PaymentIntent en el backend
      final response = await _dioClient.post(
        'payments/create-payment-intent',
        data: {
          'userId': userId,
          'planId': planId,
          'isAnnual': isAnnual,
        },
      );

      // 2. Validar respuesta del backend
      if (response.data == null || response.data['clientSecret'] == null) {
        throw 'Respuesta inválida del servidor';
      }

      // 3. Obtener el client_secret del PaymentIntent
      final clientSecret = response.data['clientSecret'] as String;

      // 4. Configurar los parámetros de pago
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          merchantDisplayName: 'PlaniCash - App Financiera',
          paymentIntentClientSecret: clientSecret,
          style: ThemeMode.light,
          billingDetails: const BillingDetails(
            name: 'Auto', // Será completado por el usuario
          ),
          // Opciones adicionales de UI
          appearance: const PaymentSheetAppearance(
            colors: PaymentSheetAppearanceColors(
              primary: Color(0xFF6366F1), // Color principal
            ),
          ),
        ),
      );

      // 5. Mostrar la hoja de pago nativa
      await Stripe.instance.presentPaymentSheet();

      // 6. Si llegamos aquí sin excepción, el pago fue exitoso
      return {
        'success': true,
        'paymentIntentId': response.data['paymentIntentId'],
      };
    } on StripeException catch (e) {
      // Manejo específico de errores de Stripe
      print('❌ StripeException: ${e.error.code}');
      print('   Message: ${e.error.message}');
      print('   LocalizedMessage: ${e.error.localizedMessage}');
      final errorMessage = _handleStripeError(e);
      throw errorMessage;
    } on DioException catch (e) {
      print('❌ DioException: ${e.type}');
      print('   StatusCode: ${e.response?.statusCode}');
      print('   Response: ${e.response?.data}');
      final errorMessage = _handleDioError(e);
      throw 'Error al procesar el pago: $errorMessage';
    } catch (e) {
      print('❌ Error inesperado: $e');
      throw 'Error inesperado: ${e.toString()}';
    }
  }

  /// Maneja errores específicos de Stripe
  String _handleStripeError(StripeException e) {
    switch (e.error.code) {
      case FailureCode.Canceled:
        return 'Pago cancelado por el usuario';
      case FailureCode.Failed:
        return 'El pago falló. Por favor, intenta nuevamente';
      case FailureCode.Timeout:
        return 'Tiempo de espera agotado. Verifica tu conexión';
      default:
        return e.error.localizedMessage ?? 'Error al procesar el pago';
    }
  }

  /// Maneja errores de Dio (peticiones HTTP)
  String _handleDioError(DioException e) {
    if (e.response?.statusCode == 401) {
      return 'Sesión expirada. Por favor inicia sesión nuevamente';
    } else if (e.response?.statusCode == 404) {
      return 'Recurso no encontrado';
    } else if (e.response?.statusCode == 500) {
      return 'Error del servidor. Intenta más tarde';
    } else if (e.type == DioExceptionType.connectionTimeout) {
      return 'Tiempo de conexión agotado';
    } else if (e.type == DioExceptionType.receiveTimeout) {
      return 'Tiempo de recepción agotado';
    } else if (e.type == DioExceptionType.connectionError) {
      return 'Error de conexión. Verifica tu internet';
    }
    return e.message ?? 'Error de red';
  }

  /// Obtiene el plan activo del usuario
  Future<MyPlayGetResponse?> getMyActivePlan(int userId) async {
    try {
      final response = await _dioClient.get('plans/my-active-plan/$userId');
      return MyPlayGetResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        // El usuario no tiene un plan activo
        return null;
      }
      throw 'Error al obtener el plan activo: ${e.message}';
    } catch (e) {
      throw 'Error inesperado: $e';
    }
  }
}
