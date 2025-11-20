import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart' as dot_env;
import 'package:provider/provider.dart';
import 'package:sw2_grupal_movil/config/app_config.dart';
import 'package:sw2_grupal_movil/providers/accountProvider.dart';
import 'package:sw2_grupal_movil/providers/budgetProvider.dart';
import 'package:sw2_grupal_movil/providers/stripeProvider.dart';
import 'package:sw2_grupal_movil/providers/transactionProvider.dart';
import 'package:sw2_grupal_movil/providers/themeProvider.dart';
import 'package:sw2_grupal_movil/screens/auth/LoginScreen.dart';
import 'providers/authProvider.dart';

// Clase base segura para todos tus ChangeNotifiers
class SafeChangeNotifier extends ChangeNotifier {
  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) {
      super.notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Cargar variables de entorno desde .env
  try {
    await dot_env.dotenv.load();
    print('✅ Archivo .env cargado correctamente');
  } catch (e) {
    print('❌ Error al cargar .env: $e');
  }

  // Inicializa Stripe con la clave publicable desde .env
  Stripe.publishableKey = AppConfig.stripePublishableKey;
  
  // Mostrar estado de configuración en debug
  AppConfig.printConfigStatus();

  // Configuración para múltiples providers en la raíz de la aplicación
  runApp(
    MultiProvider(
      providers: [
        // Añadimos el AuthProvider
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AccountProvider()),
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProvider(create: (_) => StripeProvider()),
        ChangeNotifierProvider(create: (_) => BudgetProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Mi Aplicación',
          theme: themeProvider.lightTheme,
          darkTheme: themeProvider.darkTheme,
          themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('es', 'ES'), // Español
            Locale('en', 'US'), // Inglés como fallback
          ],
          locale: const Locale('es', 'ES'),
          home: const LoginScreen(),
        );
      },
    );
  }
}
