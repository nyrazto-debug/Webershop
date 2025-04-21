import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CarritoScreen extends StatelessWidget {
  const CarritoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Citas'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.black,
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('usuarios')
            .doc(uid)
            .collection('citas')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.shopping_cart_outlined, color: Colors.amber, size: 80),
                  SizedBox(height: 16),
                  Text(
                    'Agendar cita - Carrito vacío',
                    style: TextStyle(color: Colors.white70, fontSize: 18),
                  ),
                ],
              ),
            );
          }

          final citas = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: citas.length,
            itemBuilder: (context, index) {
              final cita = citas[index];
              final nombreTienda = cita['nombreTienda'] ?? 'Tienda';
              final logoUrl = cita['logoTienda'] ?? '';
              final servicio = cita['servicio'] ?? 'Servicio';
              final total = cita['precio']?.toDouble() ?? 0.0;
              final fecha = cita['fecha'] ?? 'Fecha';
              final hora = cita['hora'] ?? 'Hora';

              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color.fromRGBO(255, 191, 0, 0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color.fromRGBO(0, 0, 0, 0.4),
                      offset: const Offset(0, 4),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: CircleAvatar(
                        backgroundImage: NetworkImage(logoUrl),
                        radius: 36,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        nombreTienda,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Divider(color: Colors.white24),
                    const SizedBox(height: 8),
                    Text('Servicio:', style: TextStyle(color: Colors.amber[300])),
                    Text(servicio, style: const TextStyle(color: Colors.white)),
                    const SizedBox(height: 8),
                    Text('Fecha y Hora:', style: TextStyle(color: Colors.amber[300])),
                    Text('$fecha a las $hora', style: const TextStyle(color: Colors.white)),
                    const SizedBox(height: 8),
                    Text('Total a pagar:', style: TextStyle(color: Colors.amber[300])),
                    Text('\$${total.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
