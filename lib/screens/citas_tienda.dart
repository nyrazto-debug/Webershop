import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CitasTienda extends StatelessWidget {
  const CitasTienda({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Citas Agendadas'),
        backgroundColor: Colors.amber,
        foregroundColor: Colors.black,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('citas')
            .where('tiendaId', isEqualTo: uid)
            .orderBy('fecha', descending: false)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.amber),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No hay citas registradas.',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          final citas = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: citas.length,
            itemBuilder: (context, index) {
              final cita = citas[index].data() as Map<String, dynamic>;

              return Card(
                color: Colors.grey[900],
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(
                    cita['servicio'] ?? 'Servicio no especificado',
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  subtitle: Text(
                    'Cliente: ${cita['clienteNombre'] ?? 'Sin nombre'}\n'
                    'Empleado: ${cita['empleadoNombre'] ?? 'No asignado'}\n'
                    'Fecha: ${cita['fecha']} - Hora: ${cita['hora']}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  trailing: Text(
                    'L${(cita['precio'] ?? 0).toString()}',
                    style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
