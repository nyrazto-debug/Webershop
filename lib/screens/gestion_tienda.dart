import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'package:wbershop/screens/agregar_servicio_empleado.dart';
import 'package:wbershop/screens/ver_servicios_empleado.dart';
import 'package:wbershop/screens/configurar_horario_empleado.dart';
import 'package:wbershop/screens/subir_imagenes_tienda_screen.dart';
import 'package:wbershop/screens/configurar_horario_tienda_screen.dart';

class GestionTiendaScreen extends StatefulWidget {
  const GestionTiendaScreen({super.key});

  @override
  State<GestionTiendaScreen> createState() => _GestionTiendaScreenState();
}

class _GestionTiendaScreenState extends State<GestionTiendaScreen> {
  String? logoUrl;
  String? nombreTienda;
  String? categoriaSeleccionada;
  final uid = FirebaseAuth.instance.currentUser!.uid;
  List<String> categorias = [];
  List<Map<String, dynamic>> empleados = [];
  final TextEditingController nuevaCategoriaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarDatosTienda();
    cargarEmpleados();
    cargarCategorias();
  }

  Future<void> cargarDatosTienda() async {
    final doc = await FirebaseFirestore.instance.collection('tiendas').doc(uid).get();
    if (doc.exists) {
      setState(() {
        logoUrl = doc['logoUrl'];
        nombreTienda = doc['nombre'];
        categoriaSeleccionada = doc['categoria'];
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

  Future<void> cargarCategorias() async {
    final snapshot = await FirebaseFirestore.instance.collection('categorias').get();
    setState(() {
      categorias = snapshot.docs.map((doc) => doc['nombre'].toString()).toList();
    });
  }

  Future<void> guardarCategoria() async {
    if (categoriaSeleccionada == 'Nueva categoría') {
      final nueva = nuevaCategoriaController.text.trim();
      if (nueva.isEmpty) return;
      await FirebaseFirestore.instance.collection('categorias').add({'nombre': nueva});
      await FirebaseFirestore.instance.collection('tiendas').doc(uid).update({'categoria': nueva});
      setState(() {
        categoriaSeleccionada = nueva;
        categorias.add(nueva);
      });
    } else {
      await FirebaseFirestore.instance.collection('tiendas').doc(uid).update({'categoria': categoriaSeleccionada});
    }
  }

  Future<void> agregarEmpleado() async {
    final nombreController = TextEditingController();
    XFile? imagen;

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text('Agregar empleado', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () async {
                  final picker = ImagePicker();
                  final pickedImage = await picker.pickImage(source: ImageSource.gallery);
                  if (pickedImage != null) {
                    setStateDialog(() => imagen = pickedImage);
                  }
                },
                child: CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.amber,
                  backgroundImage: imagen != null ? FileImage(File(imagen!.path)) : null,
                  child: imagen == null ? const Icon(Icons.person, size: 30, color: Colors.black) : null,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nombreController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Nombre del empleado',
                  hintStyle: TextStyle(color: Colors.white54),
                ),
              ),
            ],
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
                if (nombre.isEmpty) return;

                final empleadoRef = await FirebaseFirestore.instance
                    .collection('tiendas')
                    .doc(uid)
                    .collection('empleados')
                    .add({'nombre': nombre});

                if (imagen != null) {
                  final ref = FirebaseStorage.instance
                      .ref()
                      .child('empleados_fotos/${empleadoRef.id}.jpg');
                  await ref.putFile(File(imagen!.path));
                  final fotoUrl = await ref.getDownloadURL();
                  await empleadoRef.update({'fotoUrl': fotoUrl});
                }

                await cargarEmpleados();
                Navigator.pop(context);
              },
            ),
          ],
        ),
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
            DropdownButtonFormField<String>(
              value: categoriaSeleccionada,
              dropdownColor: Colors.grey[900],
              decoration: InputDecoration(
                labelText: 'Categoría',
                labelStyle: const TextStyle(color: Colors.amber),
                filled: true,
                fillColor: Colors.grey[850],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              style: const TextStyle(color: Colors.white),
              items: [
                ...categorias.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))),
                const DropdownMenuItem(value: 'Nueva categoría', child: Text('Nueva categoría')),
              ],
              onChanged: (value) {
                setState(() {
                  categoriaSeleccionada = value;
                });
              },
              onSaved: (_) => guardarCategoria(),
            ),
            if (categoriaSeleccionada == 'Nueva categoría')
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: TextField(
                  controller: nuevaCategoriaController,
                  decoration: InputDecoration(
                    hintText: 'Ingresa nueva categoría',
                    hintStyle: const TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: Colors.grey[850],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: guardarCategoria,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
              ),
              child: const Text('Guardar categoría'),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ConfigurarHorarioTiendaScreen(tiendaId: uid)),
                );
              },
              icon: const Icon(Icons.access_time),
              label: const Text('Horario de atención de la tienda'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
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
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundImage: empleado['fotoUrl'] != null
                            ? NetworkImage(empleado['fotoUrl'])
                            : null,
                        child: empleado['fotoUrl'] == null
                            ? const Icon(Icons.person)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          empleado['nombre'] ?? '',
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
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
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SubirImagenesTiendaScreen(tiendaId: uid),
                  ),
                );
              },
              icon: const Icon(Icons.photo_library),
              label: const Text('Gestionar imágenes de tienda'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
