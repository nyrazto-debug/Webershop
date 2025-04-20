import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../screens/agendar_cita_screen.dart';

class PerfilTienda extends StatelessWidget {
  final String tiendaId;

  const PerfilTienda({super.key, required this.tiendaId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Perfil de Tienda'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('tiendas').doc(tiendaId).get(),
        builder: (context, tiendaSnapshot) {
          if (tiendaSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }

          if (!tiendaSnapshot.hasData || !tiendaSnapshot.data!.exists) {
            return const Center(child: Text('Tienda no encontrada', style: TextStyle(color: Colors.white)));
          }

          final tiendaData = tiendaSnapshot.data!.data() as Map<String, dynamic>;

          return Column(
            children: [
              const SizedBox(height: 20),
              CircleAvatar(
                backgroundImage: NetworkImage(tiendaData['logoUrl'] ?? ''),
                radius: 50,
              ),
              const SizedBox(height: 16),
              Text(
                tiendaData['nombre'] ?? '',
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                tiendaData['categoria'] ?? '',
                style: const TextStyle(color: Colors.amber, fontSize: 18),
              ),
              const SizedBox(height: 20),
              const Divider(color: Colors.white24),
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text('Servicios disponibles', style: TextStyle(color: Colors.amber, fontSize: 20)),
              ),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('tiendas')
                      .doc(tiendaId)
                      .collection('servicios')
                      .snapshots(),
                  builder: (context, serviciosSnapshot) {
                    if (serviciosSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.amber));
                    }

                    if (!serviciosSnapshot.hasData || serviciosSnapshot.data!.docs.isEmpty) {
                      return const Center(
                        child: Text('Esta tienda aún no tiene servicios.', style: TextStyle(color: Colors.white70)),
                      );
                    }

                    final servicios = serviciosSnapshot.data!.docs;

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: servicios.length,
                      itemBuilder: (context, index) {
                        final servicio = servicios[index];
                        final nombre = servicio['nombre'] ?? '';
                        final descripcion = servicio['descripcion'] ?? '';
                        final precio = servicio['precio']?.toDouble() ?? 0.0;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[900],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color.fromRGBO(255, 191, 0, 0.3), // Amber con 30% opacidad
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(nombre, style: const TextStyle(color: Colors.white, fontSize: 18)),
                              const SizedBox(height: 6),
                              Text(descripcion, style: const TextStyle(color: Colors.white70)),
                              const SizedBox(height: 6),
                              Text('\$${precio.toStringAsFixed(2)}',
                                  style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AgendarCitaScreen(
                                          tiendaId: tiendaId,
                                          servicio: nombre,
                                        ),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.amber,
                                    foregroundColor: Colors.black,
                                  ),
                                  child: const Text('Agendar'),
                                ),
                              )
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
