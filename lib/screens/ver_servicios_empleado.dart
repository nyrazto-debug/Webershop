import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class VerServiciosEmpleadoScreen extends StatefulWidget {
  final String empleadoId;
  final String nombreEmpleado;

  const VerServiciosEmpleadoScreen({
    super.key,
    required this.empleadoId,
    required this.nombreEmpleado,
  });

  @override
  State<VerServiciosEmpleadoScreen> createState() => _VerServiciosEmpleadoScreenState();
}

class _VerServiciosEmpleadoScreenState extends State<VerServiciosEmpleadoScreen> {
  List<Map<String, dynamic>> servicios = [];
  final uid = FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    cargarServicios();
  }

  Future<void> cargarServicios() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('tiendas')
        .doc(uid)
        .collection('empleados')
        .doc(widget.empleadoId)
        .collection('servicios')
        .get();

    setState(() {
      servicios = snapshot.docs.map((e) {
        final data = e.data();
        data['id'] = e.id;
        return data;
      }).toList();
    });
  }

  Future<void> eliminarServicio(String servicioId) async {
    await FirebaseFirestore.instance
        .collection('tiendas')
        .doc(uid)
        .collection('empleados')
        .doc(widget.empleadoId)
        .collection('servicios')
        .doc(servicioId)
        .delete();
    await cargarServicios();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
        title: Text('Servicios de ${widget.nombreEmpleado}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: servicios.isEmpty
            ? const Center(
                child: Text(
                  'No hay servicios registrados',
                  style: TextStyle(color: Colors.white54),
                ),
              )
            : ListView.builder(
                itemCount: servicios.length,
                itemBuilder: (context, index) {
                  final servicio = servicios[index];
                  return Card(
                    color: Colors.grey[850],
                    child: ListTile(
                      title: Text(
                        servicio['nombre'] ?? '',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Duración: ${servicio['duracion']} min\nPrecio: L${servicio['precio'].toString()}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => eliminarServicio(servicio['id']),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
