import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_slideshow/flutter_image_slideshow.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'main_cliente_screen.dart'; // Cambiado: para navegación correcta
import 'agendar_cita_calendar.dart';

class DetalleTiendaScreen extends StatefulWidget {
  final String tiendaId;

  const DetalleTiendaScreen({super.key, required this.tiendaId});

  @override
  State<DetalleTiendaScreen> createState() => _DetalleTiendaScreenState();
}

class _DetalleTiendaScreenState extends State<DetalleTiendaScreen> {
  Future<double> obtenerRating(String empleadoId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('tiendas')
        .doc(widget.tiendaId)
        .collection('empleados')
        .doc(empleadoId)
        .collection('calificaciones')
        .get();

    if (snapshot.docs.isEmpty) return 0;
    final total = snapshot.docs.fold<double>(
      0.0,
      (sum, doc) => sum + (doc['estrella'] ?? 0),
    );

    return total / snapshot.docs.length;
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('citas')
          .where('clienteId', isEqualTo: uid)
          .where('estado', isEqualTo: 'pendiente') // Opcional: solo citas activas
          .snapshots(),
      builder: (context, citasSnapshot) {
        int totalCitas = citasSnapshot.data?.docs.length ?? 0;

        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance.collection('tiendas').doc(widget.tiendaId).get(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                backgroundColor: Colors.black,
                body: Center(child: CircularProgressIndicator(color: Colors.amber)),
              );
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Scaffold(
                backgroundColor: Colors.black,
                body: Center(child: Text('Tienda no encontrada', style: TextStyle(color: Colors.white))),
              );
            }

            final datos = snapshot.data!.data() as Map<String, dynamic>?;
            final nombre = datos?['nombre'] ?? 'Tienda';
            final logoUrl = datos?['logoUrl'] ?? '';
            final direccion = datos?['direccion'] ?? 'No especificada';
            final telefono = datos?['telefono'] ?? 'No disponible';
            final imagenes = (datos?['imagenes'] as List?)?.cast<String>() ?? [];

            return Scaffold(
              backgroundColor: Colors.black,
              appBar: AppBar(
                backgroundColor: Colors.orange[700],
                foregroundColor: Colors.black,
                title: Text(nombre),
                actions: [
                  Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.shopping_cart_outlined),
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const MainClienteScreen(initialIndex: 2)), // Ir a carrito
                          );
                        },
                      ),
                      if (totalCitas > 0)
                        Positioned(
                          right: 6,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              totalCitas.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  )
                ],
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    CircleAvatar(
                      backgroundImage: NetworkImage(logoUrl),
                      radius: 50,
                    ),
                    const SizedBox(height: 16),
                    Text(nombre,
                        style: const TextStyle(
                          color: Colors.amber,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        )),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.white70),
                        const SizedBox(width: 8),
                        Expanded(child: Text(direccion, style: const TextStyle(color: Colors.white70))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.phone, color: Colors.white70),
                        const SizedBox(width: 8),
                        Text(telefono, style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (imagenes.isNotEmpty)
                      ImageSlideshow(
                        height: 180,
                        indicatorColor: Colors.amber,
                        autoPlayInterval: 3000,
                        isLoop: true,
                        children: imagenes.map((url) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(url, fit: BoxFit.cover, width: double.infinity),
                          );
                        }).toList(),
                      )
                    else
                      const Text(
                        'Esta tienda aún no ha subido imágenes',
                        style: TextStyle(color: Colors.white54),
                      ),
                    const SizedBox(height: 30),
                    const Text('Empleados',
                        style: TextStyle(color: Colors.amber, fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    FutureBuilder<QuerySnapshot>(
                      future: FirebaseFirestore.instance
                          .collection('tiendas')
                          .doc(widget.tiendaId)
                          .collection('empleados')
                          .get(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Text('No hay empleados aún', style: TextStyle(color: Colors.white54));
                        }

                        final empleados = snapshot.data!.docs;

                        return Column(
                          children: empleados.map((empleado) {
                            final datos = empleado.data() as Map<String, dynamic>;
                            final nombreEmpleado = datos['nombre'] ?? '';
                            final fotoUrl = datos['fotoUrl'] ?? '';
                            final empleadoId = empleado.id;

                            return FutureBuilder<double>(
                              future: obtenerRating(empleadoId),
                              builder: (context, ratingSnapshot) {
                                final rating = ratingSnapshot.data ?? 0;

                                return Card(
                                  color: Colors.grey[900],
                                  margin: const EdgeInsets.symmetric(vertical: 8),
                                  child: ExpansionTile(
                                    leading: CircleAvatar(
                                      backgroundImage: fotoUrl.isNotEmpty ? NetworkImage(fotoUrl) : null,
                                      child: fotoUrl.isEmpty ? const Icon(Icons.person) : null,
                                    ),
                                    title: Text(nombreEmpleado,
                                        style: const TextStyle(color: Colors.white)),
                                    subtitle: Row(
                                      children: List.generate(5, (i) {
                                        return Icon(
                                          i < rating.round()
                                              ? Icons.star
                                              : Icons.star_border,
                                          color: Colors.amber,
                                          size: 18,
                                        );
                                      }),
                                    ),
                                    children: [
                                      StreamBuilder<QuerySnapshot>(
                                        stream: FirebaseFirestore.instance
                                            .collection('tiendas')
                                            .doc(widget.tiendaId)
                                            .collection('empleados')
                                            .doc(empleadoId)
                                            .collection('servicios')
                                            .snapshots(),
                                        builder: (context, serviciosSnapshot) {
                                          if (!serviciosSnapshot.hasData) {
                                            return const Center(child: CircularProgressIndicator());
                                          }

                                          final servicios = serviciosSnapshot.data!.docs;

                                          if (servicios.isEmpty) {
                                            return const Padding(
                                              padding: EdgeInsets.all(12.0),
                                              child: Text('No tiene servicios asignados.',
                                                  style: TextStyle(color: Colors.white70)),
                                            );
                                          }

                                          return Column(
                                            children: servicios.map((servicio) {
                                              final data = servicio.data() as Map<String, dynamic>;
                                              final nombreServicio = data['nombre'] ?? '';
                                              final duracion = data['duracion'] ?? 30;
                                              final precio = data['precio'] ?? 0;

                                              return ListTile(
                                                title: Text(nombreServicio,
                                                    style: const TextStyle(
                                                        color: Colors.amber, fontWeight: FontWeight.bold)),
                                                subtitle: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text('Duración: $duracion min',
                                                        style: const TextStyle(color: Colors.white70)),
                                                    Text('Precio: L$precio',
                                                        style: const TextStyle(color: Colors.white70)),
                                                  ],
                                                ),
                                                trailing: ElevatedButton(
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: Colors.amber,
                                                    foregroundColor: Colors.black,
                                                  ),
                                                  onPressed: () {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (_) => AgendarCitaCalendarScreen(
                                                          tiendaId: widget.tiendaId,
                                                          empleadoId: empleadoId,
                                                          servicio: nombreServicio,
                                                          duracion: duracion,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                  child: const Text('Agendar'),
                                                ),
                                              );
                                            }).toList(),
                                          );
                                        },
                                      )
                                    ],
                                  ),
                                );
                              },
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
