import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AgregarServicioEmpleadoScreen extends StatefulWidget {
  final String empleadoId;
  final String nombreEmpleado;

  const AgregarServicioEmpleadoScreen({
    super.key,
    required this.empleadoId,
    required this.nombreEmpleado,
  });

  @override
  State<AgregarServicioEmpleadoScreen> createState() => _AgregarServicioEmpleadoScreenState();
}

class _AgregarServicioEmpleadoScreenState extends State<AgregarServicioEmpleadoScreen> {
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController duracionController = TextEditingController();
  final TextEditingController precioController = TextEditingController();

  Future<void> guardarServicio() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final nombre = nombreController.text.trim();
    final duracion = int.tryParse(duracionController.text.trim()) ?? 0;
    final precio = double.tryParse(precioController.text.trim()) ?? 0.0;

    if (nombre.isEmpty || duracion <= 0 || precio <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos correctamente')),
      );
      return;
    }

    final servicioData = {
      'nombre': nombre,
      'duracion': duracion,
      'precio': precio,
      'empleadoId': widget.empleadoId,
    };

    // Guardar dentro del subgrupo del empleado
    await FirebaseFirestore.instance
        .collection('tiendas')
        .doc(uid)
        .collection('empleados')
        .doc(widget.empleadoId)
        .collection('servicios')
        .add(servicioData);

    // Guardar también en la colección general de servicios de la tienda
    await FirebaseFirestore.instance
        .collection('tiendas')
        .doc(uid)
        .collection('servicios')
        .add(servicioData);

    if (!mounted) return;
    Navigator.pop(context); // Volver atrás luego de guardar
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Servicios de ${widget.nombreEmpleado}'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: nombreController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Nombre del servicio',
                labelStyle: TextStyle(color: Colors.amber),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.amber)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: duracionController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Duración (minutos)',
                labelStyle: TextStyle(color: Colors.amber),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.amber)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: precioController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Precio (L)',
                labelStyle: TextStyle(color: Colors.amber),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.amber)),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: guardarServicio,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Guardar servicio'),
            ),
          ],
        ),
      ),
    );
  }
}
