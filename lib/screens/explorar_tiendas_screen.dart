import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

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

          final tiendas = snapshot.data!.docs;

          return ListView.builder(
            itemCount: tiendas.length,
            itemBuilder: (context, index) {
              final tienda = tiendas[index].data() as Map<String, dynamic>;

              return Card(
                color: Colors.grey[900],
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: ListTile(
                  title: Text(tienda['nombre'], style: const TextStyle(color: Colors.white)),
                  subtitle: Text(tienda['correo'], style: const TextStyle(color: Colors.white70)),
                  trailing: const Icon(Icons.arrow_forward_ios, color: Colors.amber),
                  onTap: () {
                    // Aquí puedes navegar al perfil de la tienda si se implementa
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Seleccionaste: ${tienda['nombre']}')),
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
