import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wbershop/screens/detalle_tienda_screen.dart';

class PantallaCategoriasTienda extends StatelessWidget {
  const PantallaCategoriasTienda({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Tiendas por categoría'),
        backgroundColor: Colors.amber,
        foregroundColor: Colors.black,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('categorias').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No hay categorías registradas',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          final categorias = snapshot.data!.docs.map((doc) => doc['nombre'] as String).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: categorias.length,
            itemBuilder: (context, index) {
              final categoria = categorias[index];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ListaTiendasPorCategoria(categoria: categoria),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[900],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.amber),
                    ),
                    child: Text(
                      categoria,
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class ListaTiendasPorCategoria extends StatelessWidget {
  final String categoria;
  const ListaTiendasPorCategoria({super.key, required this.categoria});

  @override
  Widget build(BuildContext context) {
    final filtroCategoria = categoria.toLowerCase().trim(); // Estándar para comparación

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Tiendas de $categoria'),
        backgroundColor: Colors.amber,
        foregroundColor: Colors.black,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('tiendas')
            .where('categoria', isEqualTo: filtroCategoria)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                'No hay tiendas en esta categoría',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          final tiendas = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tiendas.length,
            itemBuilder: (context, index) {
              final tienda = tiendas[index].data() as Map<String, dynamic>;

              return Card(
                color: Colors.grey[900],
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: tienda['logoUrl'] != null && tienda['logoUrl'].toString().isNotEmpty
                      ? CircleAvatar(backgroundImage: NetworkImage(tienda['logoUrl']))
                      : const CircleAvatar(child: Icon(Icons.store)),
                  title: Text(tienda['nombre'] ?? 'Sin nombre', style: const TextStyle(color: Colors.white)),
                  subtitle: Text(tienda['correo'] ?? '', style: const TextStyle(color: Colors.white70)),
                  trailing: const Icon(Icons.arrow_forward_ios, color: Colors.amber),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetalleTiendaScreen(tiendaId: tiendas[index].id),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
