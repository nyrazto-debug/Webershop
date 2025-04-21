import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DetalleTiendaScreen extends StatelessWidget {
  final String tiendaId;

  const DetalleTiendaScreen({super.key, required this.tiendaId});

  @override
  Widget build(BuildContext context) {
    debugPrint('🆔 ID recibido en DetalleTiendaScreen: $tiendaId'); // 👈 Aquí
    
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Mi tienda'),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('tiendas').doc(tiendaId).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }

          debugPrint('✅ Future completado. Leyendo documento de tienda...');

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text('Tienda no encontrada', style: TextStyle(color: Colors.white)),
            );
          }

          final tienda = snapshot.data!;
          final datos = tienda.data() as Map<String, dynamic>?;

          debugPrint('📄 Datos crudos del documento: $datos');

          if (datos == null) {
            return const Center(
              child: Text('Datos no disponibles', style: TextStyle(color: Colors.white)),
            );
          }

          final nombre = datos['nombre'] ?? 'Nombre no disponible';
          final logoUrl = datos['logoUrl'] ?? '';
          final ubicacion = datos['ubicacion'] ?? 'No especificada';
          final telefono = datos['telefono'] ?? 'No disponible';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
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
                ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Navegar a agendar cita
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
          );
        },
      ),
    );
  }
}
