import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'detalle_tienda_screen.dart';

class TiendasDisponiblesScreen extends StatelessWidget {
  const TiendasDisponiblesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Tiendas disponibles'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('tiendas').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No hay tiendas registradas aún.', style: TextStyle(color: Colors.white)),
            );
          }

          final tiendas = snapshot.data!.docs;

          return ListView.builder(
            itemCount: tiendas.length,
            itemBuilder: (context, index) {
              final tienda = tiendas[index];
              final nombre = tienda['nombre'] ?? '';
              final logoUrl = tienda['logoUrl'] ?? '';
              final categoria = tienda['categoria'] ?? 'Sin categoría';
              final tiendaId = tienda.id;

              // 🐛 Debug para verificar el ID que se pasa
              debugPrint('🟨 Tocando tienda: $nombre con ID: $tiendaId');

              return Card(
                color: Colors.grey[900],
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: NetworkImage(logoUrl),
                    backgroundColor: Colors.grey[800],
                  ),
                  title: Text(nombre, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text(categoria, style: const TextStyle(color: Colors.amber)),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetalleTiendaScreen(tiendaId: tiendaId),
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
