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
  User? user;
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    obtenerDatosTienda();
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
          cargando = false;
        });
      } else {
        // No se encontró la tienda, redirigir o cerrar sesión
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
    final horario = tiendaData?['horario'];
    final horaInicio = horario?['inicio'] ?? '00:00';
    final horaFin = horario?['fin'] ?? '00:00';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Perfil de la tienda'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
        actions: [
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
            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.amber,
              child: Icon(Icons.storefront, size: 50, color: Colors.black),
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
            Text('$horaInicio - $horaFin', style: const TextStyle(color: Colors.white)),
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
