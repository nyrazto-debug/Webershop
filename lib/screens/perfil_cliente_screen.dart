import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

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
  String? fotoUrl;

  @override
  void initState() {
    super.initState();
    verificarUsuario();
  }

  Future<void> verificarUsuario() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/login');
        return;
      }

      user = currentUser;

      final doc = await FirebaseFirestore.instance.collection('clientes').doc(user!.uid).get();
      debugPrint('📄 Datos obtenidos del cliente: ${doc.data()}');

      if (!mounted) return;

      if (doc.exists) {
        final data = doc.data();
        if (data != null) {
          setState(() {
            datosUsuario = data;
            telefonoController.text = data['telefono'] ?? '';
            fotoUrl = data['fotoUrl'];
            cargando = false;
          });
        }
      } else {
        await FirebaseAuth.instance.signOut();
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/login');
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
    final currentUser = FirebaseAuth.instance.currentUser;

    if (nuevoNumero.isNotEmpty && currentUser != null) {
      await FirebaseFirestore.instance
          .collection('clientes')
          .doc(currentUser.uid)
          .update({'telefono': nuevoNumero});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Número actualizado correctamente')),
      );
    }
  }

  Future<void> subirFoto() async {
    final picker = ImagePicker();
    final imagen = await picker.pickImage(source: ImageSource.gallery);
    final currentUser = FirebaseAuth.instance.currentUser;

    if (imagen == null || currentUser == null) return;

    final referencia = FirebaseStorage.instance.ref().child('fotos_perfil/${currentUser.uid}.jpg');
    await referencia.putFile(File(imagen.path));
    final urlDescarga = await referencia.getDownloadURL();

    await FirebaseFirestore.instance.collection('clientes').doc(currentUser.uid).update({'fotoUrl': urlDescarga});

    setState(() {
      fotoUrl = urlDescarga;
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

    final nombre = datosUsuario?['nombre'] ?? 'Usuario';
    final correo = user?.email ?? '';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
        title: const Text('Perfil del cliente'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: cerrarSesion,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: subirFoto,
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.amber,
                backgroundImage: fotoUrl != null ? NetworkImage(fotoUrl!) : null,
                child: fotoUrl == null
                    ? const Icon(Icons.person, size: 50, color: Colors.black)
                    : null,
              ),
            ),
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
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/citas-cliente');
              },
              icon: const Icon(Icons.calendar_month, color: Colors.black),
              label: const Text('Mis citas', style: TextStyle(color: Colors.black)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
