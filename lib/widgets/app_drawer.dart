import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:sw2_grupal_movil/providers/authProvider.dart';
import 'package:sw2_grupal_movil/providers/accountProvider.dart';
import 'package:sw2_grupal_movil/providers/themeProvider.dart';
import 'package:sw2_grupal_movil/screens/auth/LoginScreen.dart';
import 'package:sw2_grupal_movil/screens/chatbot/ChatbotScreen.dart';
import 'package:sw2_grupal_movil/screens/profile/EditProfileScreen.dart';
import 'package:sw2_grupal_movil/screens/categories/CategoriesManagementScreen.dart';
import 'package:sw2_grupal_movil/screens/stripe/PlansScreen.dart';
import 'package:sw2_grupal_movil/screens/account/suggestionsScreen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final user = authProvider.user;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Header del drawer con información del usuario
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Theme.of(context).primaryColor,
                  Theme.of(context).primaryColor.withOpacity(0.8),
                ],
              ),
            ),
            accountName: Text(
              user?.username ?? 'Usuario',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            accountEmail: Text(
              user?.email ?? '',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white70,
              ),
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              backgroundImage: user?.fotoPerfil != null && user!.fotoPerfil!.isNotEmpty
                  ? NetworkImage(user.fotoPerfil!)
                  : null,
              child: user?.fotoPerfil == null || user!.fotoPerfil!.isEmpty
                  ? Icon(
                      CupertinoIcons.person_fill,
                      color: Theme.of(context).primaryColor,
                      size: 40,
                    )
                  : null,
            ),
          ),

          // Opciones del menú
          ListTile(
            leading: const Icon(CupertinoIcons.person_circle),
            title: const Text('Editar perfil'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EditProfileScreen(),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(CupertinoIcons.tag),
            title: const Text('Categorías'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CategoriesManagementScreen(),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(CupertinoIcons.sparkles),
            title: const Text('Sugerencias'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SuggestionsScreen(),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(CupertinoIcons.calendar_badge_plus),
            title: const Text('Plan'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PlansScreen(),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(CupertinoIcons.refresh),
            title: const Text('Recargar datos'),
            onTap: () {
              Navigator.pop(context);
              Provider.of<AccountProvider>(context, listen: false)
                  .refreshAccounts();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Datos recargados'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(CupertinoIcons.chat_bubble_2),
            title: const Text('Chatbot de ayuda'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ChatbotScreen(),
                ),
              );
            },
          ),

          const Divider(),

          // Toggle de modo noche
          SwitchListTile(
            secondary: Icon(
              themeProvider.isDarkMode
                  ? CupertinoIcons.moon_fill
                  : CupertinoIcons.sun_max,
            ),
            title: const Text('Modo noche'),
            value: themeProvider.isDarkMode,
            onChanged: (value) {
              themeProvider.toggleTheme();
            },
          ),

          const Divider(),

          // Cerrar sesión
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Cerrar sesión',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () {
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Cerrar sesión'),
                  content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        authProvider.logout();
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                          (route) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: const Text('Cerrar sesión'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

