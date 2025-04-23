import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:wbershop/screens/detalle_tienda_screen.dart';

class ExplorarTiendasScreen extends StatefulWidget {
  const ExplorarTiendasScreen({super.key});

  @override
  State<ExplorarTiendasScreen> createState() => _ExplorarTiendasScreenState();
}

class _ExplorarTiendasScreenState extends State<ExplorarTiendasScreen> {
  List<String> categorias = [];

  @override
  void initState() {
    super.initState();
    cargarCategorias();
  }

  Future<void> cargarCategorias() async {
    final snapshot = await FirebaseFirestore.instance.collection('categorias').get();
    setState(() {
      categorias = snapshot.docs.map((doc) => doc['nombre'].toString()).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Tiendas por categoría'),
        backgroundColor: Colors.amber,
        foregroundColor: Colors.black,
      ),
      body: categorias.isEmpty
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: categorias.length,
              itemBuilder: (context, index) {
                final categoria = categorias[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ListaTiendasPorCategoria(categoria: categoria),
                        ),
                      );
                    },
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
            ),
    );
  }
}

class ListaTiendasPorCategoria extends StatelessWidget {
  final String categoria;
  const ListaTiendasPorCategoria({super.key, required this.categoria});

  @override
  Widget build(BuildContext context) {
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
            .where('categoria', isEqualTo: categoria)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text('No hay tiendas en esta categoría',
                  style: TextStyle(color: Colors.white70)),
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
                  title: Text(tienda['nombre'], style: const TextStyle(color: Colors.white)),
                  subtitle: Text(tienda['correo'], style: const TextStyle(color: Colors.white70)),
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
