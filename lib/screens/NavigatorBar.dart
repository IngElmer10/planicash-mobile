import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:sw2_grupal_movil/screens/Budget/BudgetScreen.dart';
import 'package:sw2_grupal_movil/screens/health/healthScoreScreen.dart';
import 'package:sw2_grupal_movil/screens/transacction/transactionScreen.dart';
import 'package:sw2_grupal_movil/screens/transacction/CreateTransactionMenuScreen.dart';
import 'package:sw2_grupal_movil/widgets/app_drawer.dart';
import 'account/accountHomeScreen.dart';

class NavigatorBar extends StatefulWidget {
  const NavigatorBar({super.key});

  @override
  State<NavigatorBar> createState() => _NavigatorBarState();
}

class _NavigatorBarState extends State<NavigatorBar> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Lista de páginas a mostrar
  final List<Widget> _pages = const [
    AccountHomeScreen(),
    TransactionScreen(),
    CreateTransactionMenuScreen(),
    BudgetScreen(),
    HealthScoreScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // Obtenemos los colores del tema actual
    final colorScheme = Theme.of(context).colorScheme;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      key: _scaffoldKey,
      drawer: const AppDrawer(),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _pages[_selectedIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            type: BottomNavigationBarType.fixed,
            // Usar el color del tema en lugar de blanco hardcodeado
            backgroundColor: isDarkMode 
                ? const Color(0xFF1E1E1E)  // Fondo oscuro en dark mode
                : Colors.white,              // Blanco en light mode
            // Blanco cuando está seleccionado en dark mode, lila en light mode
            selectedItemColor: isDarkMode 
                ? Colors.white 
                : colorScheme.primary,
            unselectedItemColor: const Color(0xFF808080), // Gris en ambos modos
            showUnselectedLabels: true,
            selectedFontSize: 12,
            unselectedFontSize: 12,
            elevation: 0,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.creditcard),
                activeIcon: Icon(CupertinoIcons.creditcard_fill),
                label: 'Cuenta',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.arrow_right_arrow_left),
                activeIcon:
                    Icon(CupertinoIcons.arrow_right_arrow_left_circle_fill),
                label: 'Transacciones',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.add_circled),
                activeIcon: Icon(CupertinoIcons.add_circled_solid),
                label: 'Crear',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.doc_chart),
                activeIcon: Icon(CupertinoIcons.doc_chart_fill),
                label: 'Presupuestos',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.waveform_path_ecg),
                activeIcon: Icon(CupertinoIcons.person_fill),
                label: 'Salud',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder(
      child: Text('Home Page'),
    );
  }
}
