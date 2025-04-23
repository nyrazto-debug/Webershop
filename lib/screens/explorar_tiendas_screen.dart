import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'detalle_tienda_screen.dart';

class ExplorarTiendasScreen extends StatelessWidget {
  const ExplorarTiendasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Explorar Tiendas'),
        backgroundColor: Colors.amber[700],
        foregroundColor: Colors.black,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('tiendas').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No hay tiendas registradas.', style: TextStyle(color: Colors.white70)),
            );
          }

          final tiendas = snapshot.data!.docs
              .map((doc) => {
                    'id': doc.id,
                    ...doc.data() as Map<String, dynamic>,
                  })
              .where((tienda) => tienda.containsKey('categoria'))
              .toList();

          final categorias = <String, List<Map<String, dynamic>>>{};

          for (var tienda in tiendas) {
            final categoria = tienda['categoria'] ?? 'Otros';
            categorias.putIfAbsent(categoria, () => []).add(tienda);
          }

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            children: categorias.entries.map((entry) {
              final categoria = entry.key;
              final tiendasPorCategoria = entry.value;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Text(
                    categoria,
                    style: const TextStyle(color: Colors.amber, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  ...tiendasPorCategoria.map((tienda) {
                    return Card(
                      color: Colors.grey[900],
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: ListTile(
                        title: Text(tienda['nombre'], style: const TextStyle(color: Colors.white)),
                        subtitle: Text(tienda['direccion'] ?? '', style: const TextStyle(color: Colors.white70)),
                        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.amber),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetalleTiendaScreen(tiendaId: tienda['id']),
                            ),
                          );
                        },
                      ),
                    );
                  }),
                ],
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
