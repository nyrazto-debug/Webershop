import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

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
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    user = currentUser;

    final doc = await FirebaseFirestore.instance.collection('clientes').doc(user!.uid).get();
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
  }

  Future<void> guardarTelefono() async {
    final nuevoNumero = telefonoController.text.trim();
    if (nuevoNumero.isNotEmpty && user != null) {
      await FirebaseFirestore.instance
          .collection('clientes')
          .doc(user!.uid)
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
    if (imagen == null || user == null) return;

    final ref = FirebaseStorage.instance.ref().child('fotos_perfil/${user!.uid}.jpg');
    await ref.putFile(File(imagen.path));
    final url = await ref.getDownloadURL();

    await FirebaseFirestore.instance
        .collection('clientes')
        .doc(user!.uid)
        .update({'fotoUrl': url});

    setState(() {
      fotoUrl = url;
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
        title: const Text('Perfil del cliente'),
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
        padding: const EdgeInsets.all(24),
        child: ListView(
          children: [
            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: subirFoto,
                    child: CircleAvatar(
                      radius: 70,
                      backgroundColor: Colors.amber,
                      backgroundImage: fotoUrl != null ? NetworkImage(fotoUrl!) : null,
                      child: fotoUrl == null
                          ? const Icon(Icons.person, size: 60, color: Colors.black)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: subirFoto,
                    icon: const Icon(Icons.add, color: Colors.amber),
                    label: const Text('Editar', style: TextStyle(color: Colors.amber)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.amber),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Nombre', style: TextStyle(color: Colors.white70)),
            Text(nombre, style: const TextStyle(color: Colors.white, fontSize: 20)),
            const SizedBox(height: 20),
            Text('Correo', style: TextStyle(color: Colors.white70)),
            Text(correo, style: const TextStyle(color: Colors.white, fontSize: 18)),
            const SizedBox(height: 20),
            Text('Teléfono', style: TextStyle(color: Colors.white70)),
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
                  icon: const Icon(Icons.lock, color: Colors.amber),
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
