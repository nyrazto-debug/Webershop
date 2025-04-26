import 'package:flutter/material.dart';
import 'package:wbershop/screens/home_screen.dart';
import 'package:wbershop/screens/pantalla_categorias_tienda.dart';
import 'package:wbershop/screens/carrito_screen.dart';
import 'package:wbershop/screens/perfil_cliente_screen.dart';

class MainClienteScreen extends StatefulWidget {
  const MainClienteScreen({super.key});

  @override
  State<MainClienteScreen> createState() => _MainClienteScreenState();
}

class _MainClienteScreenState extends State<MainClienteScreen> {
  int _indiceSeleccionado = 0;

  final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    4,
    (index) => GlobalKey<NavigatorState>(),
  );

  void _onItemTapped(int index) {
    if (index == _indiceSeleccionado) {
      _navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
    } else {
      setState(() {
        _indiceSeleccionado = index;
      });
    }
  }

  Widget _buildOffstageNavigator(int index) {
    return Offstage(
      offstage: _indiceSeleccionado != index,
      child: Navigator(
        key: _navigatorKeys[index],
        onGenerateRoute: (routeSettings) {
          return MaterialPageRoute(
            builder: (context) => _pantallas[index],
          );
        },
      ),
    );
  }

  final List<Widget> _pantallas = const [
    HomeScreen(),
    PantallaCategoriasTienda(),
    CarritoScreen(),
    PerfilClienteScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final isFirstRouteInCurrentTab =
            !await _navigatorKeys[_indiceSeleccionado].currentState!.maybePop();
        if (isFirstRouteInCurrentTab) {
          if (_indiceSeleccionado != 0) {
            setState(() {
              _indiceSeleccionado = 0;
            });
            return false;
          }
        }
        return isFirstRouteInCurrentTab;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: List.generate(
            _pantallas.length,
            (index) => _buildOffstageNavigator(index),
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: Colors.black,
          selectedItemColor: Colors.amber,
          unselectedItemColor: Colors.white70,
          currentIndex: _indiceSeleccionado,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              label: 'Inicio',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.storefront),
              label: 'Tienda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart_outlined),
              label: 'Carrito',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
