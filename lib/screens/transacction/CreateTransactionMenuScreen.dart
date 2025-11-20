import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:sw2_grupal_movil/providers/accountProvider.dart';
import 'package:sw2_grupal_movil/screens/transacction/CreateTransactionScreen.dart';
import 'package:sw2_grupal_movil/screens/transacction/CreateTransactionVoiceScreen.dart';

class CreateTransactionMenuScreen extends StatefulWidget {
  const CreateTransactionMenuScreen({super.key});

  @override
  State<CreateTransactionMenuScreen> createState() => _CreateTransactionMenuScreenState();
}

class _CreateTransactionMenuScreenState extends State<CreateTransactionMenuScreen> {
  @override
  void initState() {
    super.initState();
    // Cargar las cuentas al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final accountProvider = Provider.of<AccountProvider>(context, listen: false);
      if (accountProvider.accounts.isEmpty) {
        accountProvider.fetchAccounts();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Transacción'),
        elevation: 0,
        automaticallyImplyLeading: false, // Quitar el botón de atrás porque estamos en una pestaña
      ),
      body: Consumer<AccountProvider>(
        builder: (context, accountProvider, _) {
          if (accountProvider.accounts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    CupertinoIcons.creditcard,
                    size: 70,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No tienes cuentas disponibles',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Crea una cuenta primero para poder agregar transacciones',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  '¿Cómo deseas crear la transacción?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                
                // Botón para crear por teclado
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: InkWell(
                    onTap: () async {
                      print('🔵 Botón de crear por teclado presionado');
                      
                      // Usar la cuenta seleccionada o la primera disponible
                      final selectedAccount = accountProvider.selectedAccount ?? 
                          (accountProvider.accounts.isNotEmpty 
                              ? accountProvider.accounts.first 
                              : null);
                      
                      print('🔵 Cuenta seleccionada: ${selectedAccount?.id} - ${selectedAccount?.name}');
                      
                      if (selectedAccount == null) {
                        print('❌ No hay cuenta seleccionada');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('No hay cuentas disponibles. Crea una cuenta primero.'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      print('✅ Navegando a CreateTransactionScreen con accountId: ${selectedAccount.id}');
                      
                      // Navegar sin reemplazar para poder volver
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CreateTransactionScreen(
                            accountId: selectedAccount.id,
                          ),
                        ),
                      );

                      print('🔵 Resultado de navegación: $result');

                      // El mensaje de confirmación se muestra en la pantalla de creación
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Builder(
                        builder: (context) {
                          final isDarkMode = Theme.of(context).brightness == Brightness.dark;
                          
                          return Row(
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  // Fondo oscuro en dark mode, con borde
                                  color: isDarkMode 
                                      ? Colors.black 
                                      : Theme.of(context).primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: isDarkMode 
                                      ? Border.all(color: const Color(0xFF424242), width: 1)
                                      : null,
                                ),
                                child: Icon(
                                  CupertinoIcons.pencil,
                                  size: 30,
                                  // Icono BLANCO en dark mode
                                  color: isDarkMode 
                                      ? Colors.white 
                                      : Theme.of(context).primaryColor,
                                ),
                              ),
                              const SizedBox(width: 20),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Por teclado',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Ingresa los datos manualmente',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                CupertinoIcons.chevron_right,
                                color: Colors.grey[400],
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Botón para crear por voz
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: InkWell(
                    onTap: () async {
                      print('🎤 Botón de crear por voz presionado');
                      
                      // Usar la cuenta seleccionada o la primera disponible
                      final selectedAccount = accountProvider.selectedAccount ?? 
                          (accountProvider.accounts.isNotEmpty 
                              ? accountProvider.accounts.first 
                              : null);
                      
                      print('🎤 Cuenta seleccionada: ${selectedAccount?.id} - ${selectedAccount?.name}');
                      
                      if (selectedAccount == null) {
                        print('❌ No hay cuenta seleccionada');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('No hay cuentas disponibles. Crea una cuenta primero.'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      print('✅ Navegando a CreateTransactionVoiceScreen con accountId: ${selectedAccount.id}');

                      // Navegar a la pantalla de voz sin reemplazar
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CreateTransactionVoiceScreen(
                            accountId: selectedAccount.id,
                          ),
                        ),
                      );

                      print('🎤 Resultado de navegación: $result');

                      // El mensaje de confirmación se muestra en la pantalla de creación
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Builder(
                        builder: (context) {
                          final isDarkMode = Theme.of(context).brightness == Brightness.dark;
                          
                          return Row(
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  // Fondo oscuro en dark mode, con borde
                                  color: isDarkMode 
                                      ? Colors.black 
                                      : Theme.of(context).primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: isDarkMode 
                                      ? Border.all(color: const Color(0xFF424242), width: 1)
                                      : null,
                                ),
                                child: Icon(
                                  CupertinoIcons.mic,
                                  size: 30,
                                  // Icono BLANCO en dark mode
                                  color: isDarkMode 
                                      ? Colors.white 
                                      : Theme.of(context).primaryColor,
                                ),
                              ),
                              const SizedBox(width: 20),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Por voz',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Di tu transacción en voz alta',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                CupertinoIcons.chevron_right,
                                color: Colors.grey[400],
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

