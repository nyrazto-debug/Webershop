import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:wbershop/screens/agendar_cita_calendar.dart';

class ServiciosEmpleadoScreen extends StatelessWidget {
  final String tiendaId;
  final String empleadoId;
  final String nombreEmpleado;

  const ServiciosEmpleadoScreen({
    super.key,
    required this.tiendaId,
    required this.empleadoId,
    required this.nombreEmpleado,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
        title: Text('Servicios de $nombreEmpleado'),
      ),
      body: FutureBuilder<QuerySnapshot>(
        future: FirebaseFirestore.instance
            .collection('tiendas')
            .doc(tiendaId)
            .collection('empleados')
            .doc(empleadoId)
            .collection('servicios')
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('Este empleado aún no tiene servicios registrados',
                  style: TextStyle(color: Colors.white54)),
            );
          }

          final servicios = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: servicios.length,
            itemBuilder: (context, index) {
              final servicio = servicios[index];
              final nombreServicio = servicio['nombre'] ?? '';
              final duracion = servicio['duracion'];
              return Card(
                color: Colors.grey[900],
                child: ListTile(
                  title: Text(
                    nombreServicio,
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    'Duración: $duracion min\nPrecio: L${servicio['precio'].toString()}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  trailing: const Icon(Icons.calendar_month, color: Colors.amber),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AgendarCitaCalendarScreen(
                          tiendaId: tiendaId,
                          empleadoId: empleadoId,
                          servicio: nombreServicio,
                          duracion: duracion,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
