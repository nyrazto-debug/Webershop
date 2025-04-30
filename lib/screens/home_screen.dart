import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_image_slideshow/flutter_image_slideshow.dart';
import 'lista_tiendas_por_categoria.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black, Colors.grey],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset('assets/logo_wbershop.png', width: 80),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'Agenda tu cita y ahorra tiempo ya',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ImageSlideshow(
                width: double.infinity,
                height: 200,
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
                    _CategoriaBox(nombre: 'Spas', imagen: 'assets/cat_spa.png'), // ✅ corregido
                    _CategoriaBox(nombre: 'Veterinarias', imagen: 'assets/cat_veterinarias.png'),
                  ],
                ),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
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
