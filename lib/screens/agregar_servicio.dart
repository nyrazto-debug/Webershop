import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AgregarServicioScreen extends StatefulWidget {
  const AgregarServicioScreen({super.key});

  @override
  State<AgregarServicioScreen> createState() => _AgregarServicioScreenState();
}

class _AgregarServicioScreenState extends State<AgregarServicioScreen> {
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController precioController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool cargando = false;

  void guardarServicio() async {
    final nombre = nombreController.text.trim();
    final precio = precioController.text.trim();

    if (nombre.isEmpty || precio.isEmpty) {
      mostrarMensaje('Todos los campos son obligatorios');
      return;
    }

    setState(() => cargando = true);

    try {
      final tiendaId = _auth.currentUser!.uid;
      await _firestore.collection('tiendas').doc(tiendaId).collection('servicios').add({
        'nombre': nombre,
        'precio': double.tryParse(precio) ?? 0.0,
      });

      if (!mounted) return;
      mostrarMensaje('Servicio agregado con éxito');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      mostrarMensaje('Error al guardar: $e');
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  void mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Agregar Servicio'),
        backgroundColor: Colors.amber[700],
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nombreController,
              decoration: const InputDecoration(
                labelText: 'Nombre del servicio',
                labelStyle: TextStyle(color: Colors.white),
                filled: true,
                fillColor: Colors.grey,
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: precioController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Precio',
                labelStyle: TextStyle(color: Colors.white),
                filled: true,
                fillColor: Colors.grey,
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 20),
            cargando
                ? const CircularProgressIndicator(color: Colors.amber)
                : ElevatedButton(
                    onPressed: guardarServicio,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber[700],
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Guardar Servicio', style: TextStyle(color: Colors.black)),
                  ),
          ],
        ),
      ),
    );
  }
}