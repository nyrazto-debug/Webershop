import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_image_slideshow/flutter_image_slideshow.dart';

import 'carrito_screen.dart';
import 'perfil_cliente_screen.dart';
import 'lista_tiendas_por_categoria.dart';
import 'pantalla_categorias_tienda.dart' as categorias;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indiceSeleccionado = 0;
  late List<Widget> pantallas;

  final List<String> imagenes = [
    'assets/barberia.webp',
    'assets/salom.jpg',
    'assets/spas.jpg',
    'assets/veterinarias.jpg',
    'assets/tatuajes.jpg',
  ];

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      debugPrint('✅ UID del usuario actual: ${user.uid}');
    } else {
      debugPrint('⚠️ No hay usuario autenticado.');
    }

    pantallas = [
      _pantallaInicio(),
      const categorias.PantallaCategoriasTienda(),
      const CarritoScreen(),
      const PerfilClienteScreen(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _indiceSeleccionado = index;
    });
  }

  Widget _pantallaInicio() {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset('assets/logo_wbershop.png', width: 60),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Text(
                        'Agenda tu cita y ahorra tiempo ya',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ImageSlideshow(
              width: double.infinity,
              height: 180,
              initialPage: 0,
              indicatorColor: Colors.amber,
              indicatorBackgroundColor: Colors.grey,
              autoPlayInterval: 4000,
              isLoop: true,
              children: imagenes
                  .map((img) => ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          img,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.9,
                physics: const NeverScrollableScrollPhysics(),
                children: const [
                  _CategoriaBox(nombre: 'Barberías', imagen: 'assets/cat_barberias.png'),
                  _CategoriaBox(nombre: 'Salones', imagen: 'assets/cat_salones.png'),
                  _CategoriaBox(nombre: 'Spa', imagen: 'assets/cat_spa.png'),
                  _CategoriaBox(nombre: 'Veterinarias', imagen: 'assets/cat_veterinarias.png'),
                ],
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: pantallas[_indiceSeleccionado],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.amber,
        unselectedItemColor: Colors.grey,
        currentIndex: _indiceSeleccionado,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'Tienda'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart_outlined), label: 'Carrito'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Perfil'),
        ],
      ),
    );
  }
}

class _CategoriaBox extends StatelessWidget {
  final String nombre;
  final String imagen;

  const _CategoriaBox({required this.nombre, required this.imagen});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ListaTiendasPorCategoria(categoria: nombre),
          ),
        );
      },
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                imagen,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(nombre, style: const TextStyle(color: Colors.white, fontSize: 14)),
        ],
      ),
    );
  }
}
