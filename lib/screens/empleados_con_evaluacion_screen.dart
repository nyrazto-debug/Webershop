import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:wbershop/screens/agendar_cita_calendar.dart';

class EmpleadosConEvaluacionScreen extends StatelessWidget {
  final String tiendaId;
  final String nombreTienda;

  const EmpleadosConEvaluacionScreen({
    super.key,
    required this.tiendaId,
    required this.nombreTienda,
  });

  Future<double> obtenerCalificacionPromedio(String empleadoId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('tiendas')
        .doc(tiendaId)
        .collection('empleados')
        .doc(empleadoId)
        .collection('calificaciones')
        .get();

    if (snapshot.docs.isEmpty) return 0.0;

    final total = snapshot.docs.fold<double>(
      0.0,
      (suma, doc) => suma + (doc.data()['estrella'] ?? 0),
    );

    return total / snapshot.docs.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Empleados de $nombreTienda'),
        backgroundColor: Colors.amber,
        foregroundColor: Colors.black,
      ),
      body: FutureBuilder<QuerySnapshot>(
        future: FirebaseFirestore.instance
            .collection('tiendas')
            .doc(tiendaId)
            .collection('empleados')
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No hay empleados disponibles', style: TextStyle(color: Colors.white70)),
            );
          }

          final empleados = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: empleados.length,
            itemBuilder: (context, index) {
              final empleado = empleados[index];
              final nombre = empleado['nombre'] ?? '';
              final empleadoId = empleado.id;

              return FutureBuilder<double>(
                future: obtenerCalificacionPromedio(empleadoId),
                builder: (context, calificacionSnapshot) {
                  final rating = calificacionSnapshot.data ?? 0.0;

                  return Card(
                    color: Colors.grey[900],
                    child: ListTile(
                      title: Text(nombre, style: const TextStyle(color: Colors.white)),
                      subtitle: Row(
                        children: List.generate(5, (i) {
                          return Icon(
                            i < rating.round()
                                ? Icons.star
                                : Icons.star_border,
                            color: Colors.amber,
                            size: 20,
                          );
                        }),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, color: Colors.amber),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AgendarCitaCalendarScreen(
                              tiendaId: tiendaId,
                              empleadoId: empleadoId,
                              servicio: 'Corte',
                              duracion: 30,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
