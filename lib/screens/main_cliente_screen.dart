import 'package:flutter/material.dart';
import 'package:wbershop/screens/home_screen.dart';
import 'package:wbershop/screens/pantalla_categorias_tienda.dart';
import 'package:wbershop/screens/carrito_screen.dart';
import 'package:wbershop/screens/perfil_cliente_screen.dart';

class MainClienteScreen extends StatefulWidget {
  final int initialIndex; // 🆕 Agregamos este parámetro

  const MainClienteScreen({super.key, this.initialIndex = 0});

  @override
  State<MainClienteScreen> createState() => _MainClienteScreenState();
}

class _MainClienteScreenState extends State<MainClienteScreen> {
  late int _indiceSeleccionado;

  final List<Widget> _pantallas = const [
    HomeScreen(),
    PantallaCategoriasTienda(),
    CarritoScreen(),
    PerfilClienteScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _indiceSeleccionado = widget.initialIndex; // 🆕 Usamos el índice recibido
  }

  void _onItemTapped(int index) {
    setState(() {
      _indiceSeleccionado = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _pantallas[_indiceSeleccionado],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.amber,
        unselectedItemColor: Colors.white70,
        currentIndex: _indiceSeleccionado,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_outlined), // ✅ Cambiado a ícono moderno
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
