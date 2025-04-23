// ... tus imports
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'package:wbershop/screens/agregar_servicio_empleado.dart';
import 'package:wbershop/screens/ver_servicios_empleado.dart';
import 'package:wbershop/screens/configurar_horario_empleado.dart';
import 'package:wbershop/screens/configurar_horario_screen.dart'; // 👈 Asegúrate de tener esta pantalla

class GestionTiendaScreen extends StatefulWidget {
  const GestionTiendaScreen({super.key});

  @override
  State<GestionTiendaScreen> createState() => _GestionTiendaScreenState();
}

class _GestionTiendaScreenState extends State<GestionTiendaScreen> {
  String? logoUrl;
  String? nombreTienda;
  String uid = FirebaseAuth.instance.currentUser!.uid;
  List<Map<String, dynamic>> empleados = [];

  @override
  void initState() {
    super.initState();
    cargarDatosTienda();
    cargarEmpleados();
  }

  Future<void> cargarDatosTienda() async {
    final doc = await FirebaseFirestore.instance.collection('tiendas').doc(uid).get();
    if (doc.exists) {
      setState(() {
        logoUrl = doc['logoUrl'];
        nombreTienda = doc['nombre'];
      });
    }
  }

  Future<void> cargarEmpleados() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('tiendas')
        .doc(uid)
        .collection('empleados')
        .get();

    setState(() {
      empleados = snapshot.docs.map((e) {
        final data = e.data();
        data['id'] = e.id;
        return data;
      }).toList();
    });
  }

  Future<void> agregarEmpleado() async {
    final nombreController = TextEditingController();
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Agregar empleado', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: nombreController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Nombre del empleado',
            hintStyle: TextStyle(color: Colors.white54),
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text('Guardar', style: TextStyle(color: Colors.amber)),
            onPressed: () async {
              final nombre = nombreController.text.trim();
              if (nombre.isNotEmpty) {
                await FirebaseFirestore.instance
                    .collection('tiendas')
                    .doc(uid)
                    .collection('empleados')
                    .add({'nombre': nombre});
                await cargarEmpleados();
              }
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Future<void> eliminarEmpleado(String empleadoId) async {
    await FirebaseFirestore.instance
        .collection('tiendas')
        .doc(uid)
        .collection('empleados')
        .doc(empleadoId)
        .delete();
    await cargarEmpleados();
  }

  Future<void> subirLogo() async {
    final picker = ImagePicker();
    final imagen = await picker.pickImage(source: ImageSource.gallery);
    if (imagen == null) return;

    final ref = FirebaseStorage.instance.ref().child('logos_tienda/$uid.jpg');
    await ref.putFile(File(imagen.path));
    final url = await ref.getDownloadURL();

    await FirebaseFirestore.instance.collection('tiendas').doc(uid).update({'logoUrl': url});

    setState(() {
      logoUrl = url;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
        title: const Text('Gestión de tienda'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Center(
              child: GestureDetector(
                onTap: subirLogo,
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.amber,
                  backgroundImage: logoUrl != null ? NetworkImage(logoUrl!) : null,
                  child: logoUrl == null
                      ? const Icon(Icons.store, color: Colors.black, size: 40)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                nombreTienda ?? '',
                style: const TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
            const SizedBox(height: 20),

            // 👉 Botón de Configurar horario de la tienda
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ConfigurarHorarioScreen()),
                );
              },
              icon: const Icon(Icons.access_time),
              label: const Text('Configurar horario de tienda'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Empleados', style: TextStyle(color: Colors.amber, fontSize: 18)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, color: Colors.amber),
                  onPressed: agregarEmpleado,
                ),
              ],
            ),
            const SizedBox(height: 10),

            for (var empleado in empleados)
              Card(
                color: Colors.grey[850],
                child: ListTile(
                  title: Text(
                    empleado['nombre'] ?? '',
                    style: const TextStyle(color: Colors.white),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.build, color: Colors.amber),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AgregarServicioEmpleadoScreen(
                                empleadoId: empleado['id'],
                                nombreEmpleado: empleado['nombre'] ?? '',
                              ),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.list, color: Colors.white),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => VerServiciosEmpleadoScreen(
                                empleadoId: empleado['id'],
                                nombreEmpleado: empleado['nombre'] ?? '',
                              ),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.schedule, color: Colors.lightBlueAccent),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ConfigurarHorarioEmpleadoScreen(
                                empleadoId: empleado['id'],
                                nombreEmpleado: empleado['nombre'] ?? '',
                              ),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => eliminarEmpleado(empleado['id']),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
