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

  Future<void> _eliminarImagen(String url) async {
    setState(() => _cargando = true);

    try {
      // Eliminar de Firebase Storage
      final ref = FirebaseStorage.instance.refFromURL(url);
      await ref.delete();

      // Eliminar del array local y actualizar Firestore
      _imagenes.remove(url);
      await FirebaseFirestore.instance.collection('tiendas').doc(widget.tiendaId).update({
        'imagenes': _imagenes,
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al eliminar imagen: $e')),
      );
    }

    setState(() => _cargando = false);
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
                            final url = _imagenes[index];
                            return Stack(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(url),
                                  ),
                                ),
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () async {
                                      final confirmar = await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          backgroundColor: Colors.grey[900],
                                          title: const Text('¿Eliminar imagen?', style: TextStyle(color: Colors.white)),
                                          content: const Text('Esta acción no se puede deshacer.', style: TextStyle(color: Colors.white70)),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, false),
                                              child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
                                            ),
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, true),
                                              child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirmar == true) {
                                        await _eliminarImagen(url);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
