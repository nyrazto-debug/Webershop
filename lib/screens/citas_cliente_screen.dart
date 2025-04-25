import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:wbershop/services/notificacion_service.dart';

class CitasClienteScreen extends StatefulWidget {
  const CitasClienteScreen({super.key});

  @override
  State<CitasClienteScreen> createState() => _CitasClienteScreenState();
}

class _CitasClienteScreenState extends State<CitasClienteScreen> {
  final user = FirebaseAuth.instance.currentUser;

  Future<List<Map<String, dynamic>>> obtenerCitas() async {
    if (user == null) return [];

    final snapshot = await FirebaseFirestore.instance
        .collection('citas')
        .where('clienteId', isEqualTo: user!.uid)
        .get();

    List<Map<String, dynamic>> citas = [];

    for (var doc in snapshot.docs) {
      final data = doc.data();
      data['id'] = doc.id;
      citas.add(data);
    }

    return citas;
  }

  Future<void> cancelarCita(String citaId, String tiendaId) async {
    await FirebaseFirestore.instance.collection('citas').doc(citaId).update({
      'estado': 'Cancelada',
    });

    await NotificacionService.enviarNotificacion(
      tiendaId: tiendaId,
      mensaje: 'Una cita ha sido cancelada por el cliente.',
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cita cancelada exitosamente')),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
        title: const Text('Mis citas'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: obtenerCitas(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'No tienes citas agendadas',
                style: TextStyle(color: Colors.white54),
              ),
            );
          }

          final citas = snapshot.data!;
          citas.sort((a, b) => a['fecha'].compareTo(b['fecha']));

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: citas.length,
            itemBuilder: (context, index) {
              final cita = citas[index];
              return Card(
                color: Colors.grey[900],
                child: ListTile(
                  title: Text(
                    cita['servicio'],
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  subtitle: Text(
                    '${cita['tiendaNombre'] ?? 'Tienda'} | ${cita['empleadoNombre'] ?? 'Empleado'}\n'
                    'Fecha: ${cita['fecha']}\n'
                    'Hora: ${cita['hora']} | Precio: L${cita['precio'] ?? '0'}\n'
                    'Estado: ${cita['estado'] ?? 'Activa'}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.redAccent),
                    onPressed: () => cancelarCita(cita['id'], cita['tiendaId']),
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
