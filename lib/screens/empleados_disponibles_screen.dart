import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:wbershop/screens/servicios_empleado_screen.dart';

class EmpleadosDisponiblesScreen extends StatelessWidget {
  final String tiendaId;
  final String nombreTienda;

  const EmpleadosDisponiblesScreen({
    super.key,
    required this.tiendaId,
    required this.nombreTienda,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
        title: Text('Empleados de $nombreTienda'),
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
              child: Text('No hay empleados disponibles',
                  style: TextStyle(color: Colors.white54)),
            );
          }

          final empleados = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: empleados.length,
            itemBuilder: (context, index) {
              final empleado = empleados[index];
              return Card(
                color: Colors.grey[900],
                child: ListTile(
                  title: Text(
                    empleado['nombre'] ?? '',
                    style: const TextStyle(color: Colors.white),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, color: Colors.amber),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ServiciosEmpleadoScreen(
                          tiendaId: tiendaId,
                          empleadoId: empleado.id,
                          nombreEmpleado: empleado['nombre'] ?? '',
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

