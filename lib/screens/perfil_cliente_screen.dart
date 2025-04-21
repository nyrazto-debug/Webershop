import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PerfilClienteScreen extends StatefulWidget {
  const PerfilClienteScreen({super.key});

  @override
  State<PerfilClienteScreen> createState() => _PerfilClienteScreenState();
}

class _PerfilClienteScreenState extends State<PerfilClienteScreen> {
  final TextEditingController telefonoController = TextEditingController();
  Map<String, dynamic>? datosUsuario;
  bool cargando = true;
  User? user;

  @override
  void initState() {
    super.initState();
    verificarUsuario();
  }

  Future<void> verificarUsuario() async {
    try {
      user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('usuarios')
            .doc(user!.uid)
            .get();

        debugPrint('📄 Datos obtenidos del usuario: ${doc.data()}');

        if (!mounted) return;

        if (doc.exists) {
          setState(() {
            datosUsuario = doc.data();
            telefonoController.text = datosUsuario?['telefono'] ?? '';
            cargando = false;
          });
        } else {
          debugPrint('⚠️ El documento del usuario no existe en la colección "usuarios".');
          setState(() {
            cargando = false;
          });
        }
      } else {
        debugPrint('⚠️ No hay usuario autenticado.');
        if (!mounted) return;
        setState(() {
          cargando = false;
        });
      }
    } catch (e) {
      debugPrint('❌ Error en verificarUsuario(): $e');
      if (!mounted) return;
      setState(() {
        cargando = false;
      });
    }
  }

  Future<void> guardarTelefono() async {
    final nuevoNumero = telefonoController.text.trim();

    if (nuevoNumero.isNotEmpty && user != null) {
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user!.uid)
          .update({'telefono': nuevoNumero});

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Número actualizado correctamente')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.amber)),
      );
    }

    if (user == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            'Inicia sesión para ver tu perfil',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    final nombre = datosUsuario?['nombre'] ?? 'Usuario';
    final correo = user?.email ?? '';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Perfil'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.person, size: 80, color: Colors.amber),
            const SizedBox(height: 20),
            Text('Nombre:', style: TextStyle(color: Colors.amber[200])),
            Text(nombre, style: const TextStyle(color: Colors.white, fontSize: 18)),
            const SizedBox(height: 16),
            Text('Correo:', style: TextStyle(color: Colors.amber[200])),
            Text(correo, style: const TextStyle(color: Colors.white, fontSize: 18)),
            const SizedBox(height: 16),
            Text('Teléfono:', style: TextStyle(color: Colors.amber[200])),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: telefonoController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Ingrese su número',
                      hintStyle: TextStyle(color: Colors.white38),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white24),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.amber),
                      ),
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.save, color: Colors.amber),
                  onPressed: guardarTelefono,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
