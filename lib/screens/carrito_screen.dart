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

    // Buscar en subcolección 'citas' del empleado
    final tiendaSnapshot = await FirebaseFirestore.instance.collection('tiendas').get();
    List<Map<String, dynamic>> citas = [];

    for (var tienda in tiendaSnapshot.docs) {
      final empleadosSnapshot = await FirebaseFirestore.instance
          .collection('tiendas')
          .doc(tienda.id)
          .collection('empleados')
          .get();

      for (var empleado in empleadosSnapshot.docs) {
        final citasSnapshot = await FirebaseFirestore.instance
            .collection('tiendas')
            .doc(tienda.id)
            .collection('empleados')
            .doc(empleado.id)
            .collection('citas')
            .where('clienteId', isEqualTo: user!.uid)
            .get();

        for (var cita in citasSnapshot.docs) {
          final data = cita.data();
          citas.add({
            'servicio': data['servicio'] ?? '',
            'tiendaNombre': data['tiendaNombre'] ?? '',
            'empleadoNombre': data['empleadoNombre'] ?? '',
            'fecha': data['fecha'] ?? '',
            'hora': data['hora'] ?? '',
            'precio': data['precio'] ?? 0,
          });
        }
      }
    }

    return citas;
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
            return const Center(
              child: CircularProgressIndicator(color: Colors.amber),
            );
          }

          final citas = snapshot.data ?? [];

          if (citas.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shopping_cart_outlined,
                      color: Colors.amber, size: 80),
                  const SizedBox(height: 20),
                  const Text(
                    'Carrito vacío - No hay citas agendadas',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          double total = 0;
          for (var cita in citas) {
            final precio =
                (cita['precio'] is num) ? cita['precio'].toDouble() : 0.0;
            total += precio;
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: citas.length,
                  itemBuilder: (context, index) {
                    final cita = citas[index];
                    return Card(
                      color: Colors.grey[900],
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(
                          cita['servicio'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                        subtitle: Text(
                          '${cita['tiendaNombre']} | ${cita['empleadoNombre']}\n'
                          'Fecha: ${cita['fecha']} - Hora: ${cita['hora']}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: Text(
                          'L${cita['precio'].toString()}',
                          style: const TextStyle(
                            color: Colors.amber,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 24,
                ),
                color: Colors.grey[850],
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total a pagar:',
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    Text(
                      'L${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.amber,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
