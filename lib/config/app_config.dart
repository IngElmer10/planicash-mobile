import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Configuración centralizada de variables de entorno
/// 
/// Esta clase proporciona acceso seguro a las variables de entorno
/// definidas en el archivo .env
class AppConfig {
  /// Clave publicable de Stripe para procesar pagos
  static String get stripePublishableKey =>
      dotenv.env['STRIPE_PUBLISHABLE_KEY'] ?? '';

  /// URL base de la API backend
  static String get apiBaseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000/api';

  /// Verifica si todas las configuraciones necesarias están presentes
  static bool get isConfigured {
    return stripePublishableKey.isNotEmpty;
  }

  /// Imprime el estado de configuración (solo para debug)
  static void printConfigStatus() {
    print('🔧 Estado de configuración:');
    print('  ✓ API Base URL: $apiBaseUrl');
    print('  ${stripePublishableKey.isNotEmpty ? "✓" : "✗"} Stripe Publishable Key: ${stripePublishableKey.isNotEmpty ? "Configurada" : "NO configurada"}');
    
    if (!isConfigured) {
      print('');
      print('⚠️  ADVERTENCIA: Algunas configuraciones faltan en el archivo .env');
      print('   Por favor, copia .env.example a .env y configura tus credenciales.');
    }
  }
}
