import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_slideshow/flutter_image_slideshow.dart';
import 'empleados_con_evaluacion_screen.dart';

class DetalleTiendaScreen extends StatelessWidget {
  final String tiendaId;

  const DetalleTiendaScreen({super.key, required this.tiendaId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('tiendas').doc(tiendaId).get(),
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

        if (datos == null) {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(child: Text('Datos no disponibles', style: TextStyle(color: Colors.white))),
          );
        }

        final nombre = datos['nombre'] ?? 'Tienda';
        final logoUrl = datos['logoUrl'] ?? '';
        final ubicacion = datos['ubicacion'] ?? 'No especificada';
        final telefono = datos['telefono'] ?? 'No disponible';
        final imagenes = (datos['imagenes'] as List?)?.cast<String>() ?? [];

        return Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.orange[700],
            foregroundColor: Colors.black,
            title: Text(nombre),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  backgroundImage: NetworkImage(logoUrl),
                  radius: 50,
                ),
                const SizedBox(height: 20),
                Text(
                  nombre,
                  style: const TextStyle(color: Colors.amber, fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.white70),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        ubicacion,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.phone, color: Colors.white70),
                    const SizedBox(width: 8),
                    Text(
                      telefono,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                if (imagenes.isNotEmpty)
                  ImageSlideshow(
                    height: 200,
                    indicatorColor: Colors.amber,
                    indicatorBackgroundColor: Colors.white24,
                    autoPlayInterval: 4000,
                    isLoop: true,
                    children: imagenes.map((url) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          url,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      );
                    }).toList(),
                  )
                else
                  const Text(
                    'Esta tienda aún no ha subido imágenes',
                    style: TextStyle(color: Colors.white54),
                  ),

                const SizedBox(height: 30),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EmpleadosConEvaluacionScreen(
                          tiendaId: tiendaId,
                          nombreTienda: nombre,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.calendar_month),
                  label: const Text('Agendar cita'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.black,
                    backgroundColor: Colors.amber,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
