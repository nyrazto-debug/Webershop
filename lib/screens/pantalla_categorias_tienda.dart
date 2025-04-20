import 'package:flutter/material.dart';
import '../categorias/lista_tiendas_por_categoria.dart'; // ✅ Importa la versión real

class PantallaCategoriasTienda extends StatelessWidget {
  const PantallaCategoriasTienda({super.key});

  void navegarACategoria(BuildContext context, String categoria) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ListaTiendasPorCategoria(categoria: categoria),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categorias = [
      'Barberías',
      'Salones',
      'Veterinarias',
      'Tatuadores',
      'Spas',
      'Clínicas',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tiendas'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: categorias.length,
          itemBuilder: (context, index) {
            final categoria = categorias[index];
            return GestureDetector(
              onTap: () => navegarACategoria(context, categoria),
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white24),
                ),
                child: Center(
                  child: Text(
                    categoria,
                    style: const TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
