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
  late Future<List<Map<String, dynamic>>> _citasFuture;

  @override
  void initState() {
    super.initState();
    _citasFuture = obtenerCitas();
  }

  Future<List<Map<String, dynamic>>> obtenerCitas() async {
    if (user == null) return [];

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
            .where('estado', isEqualTo: 'pendiente') // solo citas activas
            .get();

        for (var cita in citasSnapshot.docs) {
          final data = cita.data();
          citas.add({
            'id': cita.id,
            'tiendaId': tienda.id,
            'empleadoId': empleado.id,
            'servicio': data['servicio'] ?? '',
            'tiendaNombre': data['tiendaNombre'] ?? '',
            'empleadoNombre': data['empleadoNombre'] ?? '',
            'fecha': data['fecha'] ?? '',
            'hora': data['hora'] ?? '',
            'precio': data['precio'] ?? 0,
            'estado': data['estado'] ?? 'pendiente',
          });
        }
      }
    }

    return citas;
  }

  void _eliminarCita(String tiendaId, String empleadoId, String citaId) async {
    await FirebaseFirestore.instance
        .collection('tiendas')
        .doc(tiendaId)
        .collection('empleados')
        .doc(empleadoId)
        .collection('citas')
        .doc(citaId)
        .delete();

    setState(() {
      _citasFuture = obtenerCitas();
    });
  }

  void _mostrarOpcionesDePago(double total) {
    showModalBottomSheet(
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Selecciona un método de pago',
                  style: TextStyle(color: Colors.amber, fontSize: 18)),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.money, color: Colors.amber),
                title: const Text('Pagar en efectivo', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pago en efectivo registrado')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.account_balance, color: Colors.amber),
                title: const Text('Transferencia bancaria', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pago por transferencia registrado')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.payment, color: Colors.amber),
                title: const Text('Pagar desde la app', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pago desde app disponible en producción')),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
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
        future: _citasFuture,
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
                  const Icon(Icons.shopping_cart_outlined, color: Colors.amber, size: 80),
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
            final precio = (cita['precio'] is num) ? cita['precio'].toDouble() : 0.0;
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
                    final estadoPagado = cita['estado'] == 'pagado';

                    return Card(
                      color: Colors.grey[900],
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cita['servicio'],
                                    style: const TextStyle(color: Colors.white, fontSize: 18),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${cita['tiendaNombre']} | ${cita['empleadoNombre']}',
                                    style: const TextStyle(color: Colors.white70),
                                  ),
                                  Text(
                                    'Fecha: ${cita['fecha']} - Hora: ${cita['hora']}',
                                    style: const TextStyle(color: Colors.white70),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'L${cita['precio'].toString()}',
                                  style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  estadoPagado ? 'Pagado' : 'Pendiente',
                                  style: TextStyle(
                                    color: estadoPagado ? Colors.greenAccent : Colors.redAccent,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                  onPressed: () => _eliminarCita(
                                    cita['tiendaId'],
                                    cita['empleadoId'],
                                    cita['id'],
                                  ),
                                  tooltip: 'Eliminar cita',
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                color: Colors.grey[850],
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total a pagar:', style: TextStyle(color: Colors.white, fontSize: 18)),
                        Text('L${total.toStringAsFixed(2)}',
                            style: const TextStyle(color: Colors.amber, fontSize: 20, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () => _mostrarOpcionesDePago(total),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      child: const Text('Pagar'),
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
