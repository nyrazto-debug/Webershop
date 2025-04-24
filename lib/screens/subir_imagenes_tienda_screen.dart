import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class SubirImagenesTiendaScreen extends StatefulWidget {
  final String tiendaId;

  const SubirImagenesTiendaScreen({super.key, required this.tiendaId});

  @override
  State<SubirImagenesTiendaScreen> createState() => _SubirImagenesTiendaScreenState();
}

class _SubirImagenesTiendaScreenState extends State<SubirImagenesTiendaScreen> {
  final ImagePicker _picker = ImagePicker();
  List<String> _imagenes = [];
  bool _cargando = false;

  Future<void> _cargarImagenDesdeGaleria() async {
    final XFile? imagenSeleccionada = await _picker.pickImage(source: ImageSource.gallery);
    if (imagenSeleccionada == null) return;

    setState(() => _cargando = true);

    final String nombreArchivo = const Uuid().v4();
    final ref = FirebaseStorage.instance.ref().child('tiendas/${widget.tiendaId}/$nombreArchivo.jpg');

    await ref.putFile(File(imagenSeleccionada.path));
    final url = await ref.getDownloadURL();

    _imagenes.add(url);

    // Guardar en Firestore
    await FirebaseFirestore.instance.collection('tiendas').doc(widget.tiendaId).update({
      'imagenes': _imagenes,
    });

    setState(() => _cargando = false);
  }

  Future<void> _cargarImagenesExistentes() async {
    final doc = await FirebaseFirestore.instance.collection('tiendas').doc(widget.tiendaId).get();
    if (doc.exists) {
      final data = doc.data();
      if (data != null && data.containsKey('imagenes')) {
        final List<dynamic> urls = data['imagenes'];
        setState(() => _imagenes = urls.map((e) => e.toString()).toList());
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _cargarImagenesExistentes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Imágenes de la tienda'),
        backgroundColor: Colors.amber,
        foregroundColor: Colors.black,
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : Column(
              children: [
                ElevatedButton.icon(
                  onPressed: _cargarImagenDesdeGaleria,
                  icon: const Icon(Icons.add_a_photo),
                  label: const Text('Agregar imagen'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: _imagenes.isEmpty
                      ? const Center(
                          child: Text('No hay imágenes cargadas', style: TextStyle(color: Colors.white70)),
                        )
                      : ListView.builder(
                          itemCount: _imagenes.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(_imagenes[index]),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
