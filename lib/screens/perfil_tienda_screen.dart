import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class PerfilTiendaScreen extends StatefulWidget {
  const PerfilTiendaScreen({super.key});

  @override
  State<PerfilTiendaScreen> createState() => _PerfilTiendaScreenState();
}

class _PerfilTiendaScreenState extends State<PerfilTiendaScreen> {
  Map<String, dynamic>? tiendaData;
  User? user;
  bool cargando = true;
  String? logoUrl;
  List<Map<String, dynamic>> nuevasCitas = [];

  @override
  void initState() {
    super.initState();
    obtenerDatosTienda();
    verificarNuevasCitas();
  }

  Future<void> obtenerDatosTienda() async {
    try {
      user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final doc = await FirebaseFirestore.instance.collection('tiendas').doc(user!.uid).get();
      if (!mounted) return;

      if (doc.exists) {
        setState(() {
          tiendaData = doc.data();
          logoUrl = tiendaData?['logoUrl'];
          cargando = false;
        });
      } else {
        await FirebaseAuth.instance.signOut();
        Navigator.pushReplacementNamed(context, '/login');
      }
    } catch (e) {
      debugPrint('❌ Error al obtener tienda: $e');
      if (!mounted) return;
      setState(() {
        cargando = false;
      });
    }
  }

  Future<void> verificarNuevasCitas() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final empleados = await FirebaseFirestore.instance.collection('tiendas').doc(uid).collection('empleados').get();

    List<Map<String, dynamic>> citas = [];

    for (final emp in empleados.docs) {
      final citasSnapshot = await FirebaseFirestore.instance
          .collection('tiendas')
          .doc(uid)
          .collection('empleados')
          .doc(emp.id)
          .collection('citas')
          .orderBy('fecha', descending: true)
          .limit(1)
          .get();

      for (final cita in citasSnapshot.docs) {
        citas.add(cita.data());
      }
    }

    setState(() {
      nuevasCitas = citas;
    });
  }

  Future<void> subirLogo() async {
    final picker = ImagePicker();
    final imagen = await picker.pickImage(source: ImageSource.gallery);
    if (imagen == null || user == null) return;

    final ref = FirebaseStorage.instance.ref().child('logos_tienda/${user!.uid}.jpg');
    await ref.putFile(File(imagen.path));
    final url = await ref.getDownloadURL();

    await FirebaseFirestore.instance.collection('tiendas').doc(user!.uid).update({'logoUrl': url});
    setState(() {
      logoUrl = url;
    });
  }

  Future<void> cerrarSesion() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.amber)),
      );
    }

    final nombre = tiendaData?['nombre'] ?? 'Mi tienda';
    final correo = tiendaData?['correo'] ?? '';
    final horario = tiendaData?['horario'] as Map<String, dynamic>?;

    final dias = [
      'lunes',
      'martes',
      'miércoles',
      'jueves',
      'viernes',
      'sábado',
      'domingo',
    ];

    final diasCapitalizados = {
      'lunes': 'Lunes',
      'martes': 'Martes',
      'miércoles': 'Miércoles',
      'jueves': 'Jueves',
      'viernes': 'Viernes',
      'sábado': 'Sábado',
      'domingo': 'Domingo',
    };

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        automaticallyImplyLeading: false, // 🛑 Quitamos la flecha de retroceso
        title: const Text('Perfil de la tienda'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: () {
                  if (nuevasCitas.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('No hay citas registradas')),
                    );
                  } else {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Últimas citas'),
                        content: SizedBox(
                          width: double.maxFinite,
                          child: ListView(
                            shrinkWrap: true,
                            children: nuevasCitas.map((cita) {
                              return ListTile(
                                title: Text(cita['servicio'] ?? 'Servicio'),
                                subtitle: Text(
                                  'Empleado: ${cita['empleadoNombre'] ?? 'Empleado'}\nFecha: ${cita['fecha']}\nHora: ${cita['hora']}',
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    );
                  }
                },
              ),
              if (nuevasCitas.isNotEmpty)
                Positioned(
                  right: 11,
                  top: 11,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: cerrarSesion,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ListView(
          children: [
            const SizedBox(height: 16),
            Center(
              child: GestureDetector(
                onTap: subirLogo,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.amber,
                  backgroundImage: logoUrl != null ? NetworkImage(logoUrl!) : null,
                  child: logoUrl == null
                      ? const Icon(Icons.storefront, size: 50, color: Colors.black)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Column(
                children: [
                  Text(nombre,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(correo,
                      style: const TextStyle(color: Colors.white70, fontSize: 16)),
                ],
              ),
            ),
            const Divider(height: 40, color: Colors.white24),
            const Text('Horario de atención', style: TextStyle(color: Colors.amber, fontSize: 18)),
            const SizedBox(height: 8),
            if (horario != null)
              ...dias.map((dia) {
                final datosDia = horario[dia];
                final capitalizado = diasCapitalizados[dia]!;
                if (datosDia != null &&
                    datosDia['disponible'] == true &&
                    datosDia['inicio'] != null &&
                    datosDia['fin'] != null) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '$capitalizado: ${datosDia['inicio']} - ${datosDia['fin']}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  );
                } else {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '$capitalizado: No disponible',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  );
                }
              }).toList()
            else
              const Text('Horario no configurado', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/gestion-tienda');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Gestionar tienda'),
            ),
          ],
        ),
      ),
    );
  }
}
