import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PerfilTienda extends StatefulWidget {
  const PerfilTienda({super.key});

  @override
  State<PerfilTienda> createState() => _PerfilTiendaState();
}

class _PerfilTiendaState extends State<PerfilTienda> {
  Map<String, dynamic>? tiendaData;
  final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    obtenerDatosTienda();
  }

  Future<void> obtenerDatosTienda() async {
    try {
      final doc = await FirebaseFirestore.instance.collection('tiendas').doc(uid).get();
      if (doc.exists) {
        setState(() {
          tiendaData = doc.data();
        });
      }
    } catch (e) {
      debugPrint('Error al obtener datos de la tienda: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Perfil de la Tienda'),
        backgroundColor: Colors.amber[700],
        foregroundColor: Colors.black,
      ),
      body: tiendaData == null
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView(
                children: [
                  const SizedBox(height: 20),
                  Text(
                    tiendaData!['nombre'] ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tiendaData!['correo'] ?? '',
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const Divider(color: Colors.grey),
                  const SizedBox(height: 20),

                  // Mostrar Horario
                  const Text('Horario', style: TextStyle(color: Colors.amber, fontSize: 18)),
                  const SizedBox(height: 8),
                  Text(
                    '${tiendaData!['horario']['inicio']} - ${tiendaData!['horario']['fin']}',
                    style: const TextStyle(color: Colors.white),
                  ),

                  const SizedBox(height: 20),
                  const Text('Empleados', style: TextStyle(color: Colors.amber, fontSize: 18)),
                  const SizedBox(height: 8),
                  ..._listaEmpleados(),

                  const SizedBox(height: 20),
                  const Text('Servicios', style: TextStyle(color: Colors.amber, fontSize: 18)),
                  const SizedBox(height: 8),
                  ..._listaServicios(),

                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/gestion-tienda');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber[700],
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Gestionar tienda', style: TextStyle(color: Colors.black)),
                  ),
                ],
              ),
            ),
    );
  }

  List<Widget> _listaEmpleados() {
    final empleados = tiendaData!['empleados'] ?? [];
    if (empleados.isEmpty) {
      return [const Text('Sin empleados', style: TextStyle(color: Colors.white70))];
    }

    return List<Widget>.from(empleados.map((empleado) {
      return ListTile(
        leading: CircleAvatar(
          backgroundImage: NetworkImage(empleado['foto']),
        ),
        title: Text(empleado['nombre'], style: const TextStyle(color: Colors.white)),
        subtitle: Text('⭐ ${empleado['calificacion'] ?? 0}', style: const TextStyle(color: Colors.white70)),
      );
    }));
  }

  List<Widget> _listaServicios() {
    final servicios = tiendaData!['servicios'] ?? [];
    if (servicios.isEmpty) {
      return [const Text('Sin servicios', style: TextStyle(color: Colors.white70))];
    }

    return List<Widget>.from(servicios.map((servicio) {
      return ListTile(
        title: Text(servicio['nombre'], style: const TextStyle(color: Colors.white)),
        subtitle: Text('${servicio['duracion']} - \$${servicio['precio']}', style: const TextStyle(color: Colors.white70)),
      );
    }));
  }
}
