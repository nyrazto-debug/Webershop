import 'package:flutter/material.dart';
import 'package:wbershop/screens/home_screen.dart';
import 'package:wbershop/screens/pantalla_categorias_tienda.dart';
import 'package:wbershop/screens/carrito_screen.dart';
import 'package:wbershop/screens/perfil_cliente_screen.dart';
import 'package:wbershop/screens/detalle_tienda_screen.dart'; // Nuevo ejemplo de pantalla interna

class MainClienteScreen extends StatefulWidget {
  const MainClienteScreen({super.key});

  @override
  State<MainClienteScreen> createState() => _MainClienteScreenState();
}

class _MainClienteScreenState extends State<MainClienteScreen> {
  int _indiceSeleccionado = 0;
  String? _pantallaInterna; // Control de pantalla interna
  Map<String, dynamic>? _argsPantallaInterna; // Argumentos si se requieren

  final List<Widget> _pantallasBase = const [
    HomeScreen(),
    PantallaCategoriasTienda(),
    CarritoScreen(),
    PerfilClienteScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _indiceSeleccionado = index;
      _pantallaInterna = null; // Reset de pantallas internas
    });
  }

  void _abrirPantallaInterna(String nombrePantalla, {Map<String, dynamic>? argumentos}) {
    setState(() {
      _pantallaInterna = nombrePantalla;
      _argsPantallaInterna = argumentos;
    });
  }

  Widget _getPantallaInterna() {
    switch (_pantallaInterna) {
      case 'detalleTienda':
        final tiendaId = _argsPantallaInterna?['tiendaId'] ?? '';
        return DetalleTiendaScreen(tiendaId: tiendaId);
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          _pantallasBase[_indiceSeleccionado],
          if (_pantallaInterna != null)
            Positioned.fill(
              child: _getPantallaInterna(),
            ),
        ],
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
    );
  }
}
