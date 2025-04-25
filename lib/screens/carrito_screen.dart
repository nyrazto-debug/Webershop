import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CarritoScreen extends StatefulWidget {
  const CarritoScreen({super.key});

  @override
  State<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  final user = FirebaseAuth.instance.currentUser;

  Future<List<Map<String, dynamic>>> obtenerCitas() async {
    if (user == null) return [];

    final snapshot = await FirebaseFirestore.instance
        .collection('citas')
        .where('clienteId', isEqualTo: user!.uid)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Carrito'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: obtenerCitas(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'Agendar cita - Carrito vacío',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          final citas = snapshot.data!;
          double total = 0;
          for (var cita in citas) {
            final precio = double.tryParse(cita['precio'].toString()) ?? 0;
            total += precio;
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...citas.map((cita) => Card(
                    color: Colors.grey[900],
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${cita['tiendaNombre'] ?? 'Tienda'} - ${cita['empleadoNombre'] ?? 'Empleado'}',
                            style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Servicio: ${cita['servicio']}',
                            style: const TextStyle(color: Colors.white),
                          ),
                          Text(
                            'Fecha: ${cita['fecha']}',
                            style: const TextStyle(color: Colors.white),
                          ),
                          Text(
                            'Hora: ${cita['hora']}',
                            style: const TextStyle(color: Colors.white),
                          ),
                          Text(
                            'Precio: L${cita['precio']}',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  )),
              const SizedBox(height: 20),
              Text(
                'Total a pagar: L$total',
                textAlign: TextAlign.end,
                style: const TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          );
        },
      ),
    );
  }
}
