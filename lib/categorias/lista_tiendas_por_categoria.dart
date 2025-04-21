import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ListaTiendasPorCategoria extends StatelessWidget {
  final String categoria;

  const ListaTiendasPorCategoria({super.key, required this.categoria});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(categoria),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('tiendas')
            .where('categoria', isEqualTo: categoria)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.amber),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No hay tiendas registradas en esta categoría',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          final tiendas = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tiendas.length,
            itemBuilder: (context, index) {
              final tienda = tiendas[index];
              final data = tienda.data() as Map<String, dynamic>?;

              // Validar si el documento tiene datos
              if (data == null) {
                return const SizedBox.shrink();
              }

              final nombre = data['nombre'] ?? 'Sin nombre';
              final logoUrl = data['logoUrl'] ?? '';

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: logoUrl.isNotEmpty
                        ? NetworkImage(logoUrl)
                        : const AssetImage('assets/logo_wbershop.png') as ImageProvider,
                    radius: 24,
                  ),
                  title: Text(
                    nombre,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/perfil-tienda',
                      arguments: tienda.id,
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
