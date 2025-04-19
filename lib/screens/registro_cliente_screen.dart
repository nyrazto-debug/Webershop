import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegistroClienteScreen extends StatefulWidget {
  const RegistroClienteScreen({super.key});

  @override
  State<RegistroClienteScreen> createState() => _RegistroClienteScreenState();
}

class _RegistroClienteScreenState extends State<RegistroClienteScreen> {
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController correoController = TextEditingController();
  final TextEditingController contrasenaController = TextEditingController();
  final TextEditingController confirmarContrasenaController = TextEditingController();

  bool cargando = false;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void registrarCliente() async {
    final nombre = nombreController.text.trim();
    final correo = correoController.text.trim();
    final contrasena = contrasenaController.text.trim();
    final confirmar = confirmarContrasenaController.text.trim();

    if (nombre.isEmpty || correo.isEmpty || contrasena.isEmpty || confirmar.isEmpty) {
      mostrarMensaje('Todos los campos son obligatorios');
      return;
    }

    if (contrasena != confirmar) {
      mostrarMensaje('Las contraseñas no coinciden');
      return;
    }

    setState(() => cargando = true);

    try {
      final credenciales = await _auth.createUserWithEmailAndPassword(
        email: correo,
        password: contrasena,
      );

      await _firestore.collection('clientes').doc(credenciales.user!.uid).set({
        'nombre': nombre,
        'correo': correo,
        'uid': credenciales.user!.uid,
        'tipo': 'cliente',
      });

      if (!mounted) return;

      mostrarMensaje('Cliente registrado con éxito');
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      mostrarMensaje('Error: ${e.message}');
    } catch (e) {
      if (!mounted) return;
      mostrarMensaje('Error inesperado: $e');
    } finally {
      if (mounted) {
        setState(() => cargando = false);
      }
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
        title: const Text('Registro Cliente'),
        backgroundColor: Colors.amber[700],
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            campoTexto(controller: nombreController, label: 'Nombre completo'),
            const SizedBox(height: 12),
            campoTexto(controller: correoController, label: 'Correo electrónico'),
            const SizedBox(height: 12),
            campoTexto(controller: contrasenaController, label: 'Contraseña', ocultar: true),
            const SizedBox(height: 12),
            campoTexto(controller: confirmarContrasenaController, label: 'Confirmar contraseña', ocultar: true),
            const SizedBox(height: 20),
            cargando
                ? const Center(child: CircularProgressIndicator(color: Colors.amber))
                : ElevatedButton(
                    onPressed: registrarCliente,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber[700],
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Registrar Cliente', style: TextStyle(color: Colors.black)),
                  ),
          ],
        ),
      ),
    );
  }

  Widget campoTexto({required TextEditingController controller, required String label, bool ocultar = false}) {
    return TextField(
      controller: controller,
      obscureText: ocultar,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white),
        filled: true,
        fillColor: Colors.grey[900],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      style: const TextStyle(color: Colors.white),
    );
  }
}
