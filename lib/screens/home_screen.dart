import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // 👈 Import necesario
import 'pantalla_categorias_tienda.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indiceSeleccionado = 0;
  late final PageController _pageController;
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

    // 🔐 IMPRIMIR EL UID DEL USUARIO ACTUAL EN CONSOLA
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      debugPrint('✅ UID del usuario actual: ${user.uid}');
    } else {
      debugPrint('⚠️ No hay usuario autenticado.');
    }

    _pageController = PageController(viewportFraction: 0.85)
      ..addListener(() {
        if (_pageController.page == imagenes.length - 1) {
          Future.delayed(const Duration(milliseconds: 600), () {
            _pageController.jumpToPage(0);
          });
        }
      });

    pantallas = [
      _pantallaInicio(),
      const PantallaCategoriasTienda(),
      const Center(child: Text("Carrito", style: TextStyle(color: Colors.white))),
      const Center(child: Text("Perfil", style: TextStyle(color: Colors.white))),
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

            // Logo + eslogan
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

            // Carrusel
            SizedBox(
              height: 180,
              child: PageView.builder(
                itemCount: imagenes.length,
                controller: _pageController,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      image: DecorationImage(
                        image: AssetImage(imagenes[index]),
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // Categorías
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
                  _CategoriaBox(
                    nombre: 'Barberías',
                    imagen: 'assets/cat_barberias.png',
                  ),
                  _CategoriaBox(
                    nombre: 'Salones',
                    imagen: 'assets/cat_salones.png',
                  ),
                  _CategoriaBox(
                    nombre: 'Spa',
                    imagen: 'assets/cat_spa.png',
                  ),
                  _CategoriaBox(
                    nombre: 'Veterinarias',
                    imagen: 'assets/cat_veterinarias.png',
                  ),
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
  void dispose() {
    _pageController.dispose();
    super.dispose();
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

class _CategoriaBox extends StatelessWidget {
  final String nombre;
  final String imagen;

  const _CategoriaBox({
    required this.nombre,
    required this.imagen,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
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
        Text(
          nombre,
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
      ],
    );
  }
}
