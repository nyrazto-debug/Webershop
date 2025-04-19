import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PerfilTiendaScreen extends StatefulWidget {
  const PerfilTiendaScreen({super.key});

  @override
  State<PerfilTiendaScreen> createState() => _PerfilTiendaScreenState();
}

class _PerfilTiendaScreenState extends State<PerfilTiendaScreen> {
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
      debugPrint('Error al obtener tienda: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Mi tienda'),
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
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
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

                  // Horario
                  const Text('Horario', style: TextStyle(color: Colors.amber, fontSize: 18)),
                  const SizedBox(height: 8),
                  Text(
                    '${tiendaData!['horario']['inicio']} - ${tiendaData!['horario']['fin']}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 20),

                  // Botón para ir a gestión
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
}
