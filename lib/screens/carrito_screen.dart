import 'package:flutter/material.dart';

class CarritoScreen extends StatelessWidget {
  final bool hayCita;
  final String nombreTienda;
  final DateTime fecha;
  final double precio;

  CarritoScreen({
    super.key,
    this.hayCita = false,
    this.nombreTienda = 'Tienda',
    DateTime? fecha,
    this.precio = 0.0,
  }) : fecha = fecha ?? DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.yellow),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Carrito',
          style: TextStyle(color: Colors.yellow, fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      body: hayCita ? _buildCitaCard(context) : _buildCarritoVacio(),
    );
  }

  Widget _buildCarritoVacio() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.shopping_cart, size: 100, color: Colors.grey),
          SizedBox(height: 20),
          Text(
            'Carrito vacío',
            style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          Text(
            'Aún no has agendado ningún servicio.',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildCitaCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1C1C1C),
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.black,
                  radius: 24,
                  child: Icon(Icons.store, color: Colors.yellow, size: 30),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nombreTienda,
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Text('Data: ${_formatearFecha(fecha)}', style: const TextStyle(color: Colors.grey)),
                      Text('Hora: ${_formatearHora(fecha)}', style: const TextStyle(color: Colors.grey)),
                      Text('Precio: L${precio.toStringAsFixed(2)}', style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () {
              // Lógica para agendar la cita
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.yellow,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Agendar', style: TextStyle(fontSize: 18)),
          )
        ],
      ),
    );
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day} de abril, ${fecha.year}';
  }

  String _formatearHora(DateTime fecha) {
    final hora = fecha.hour;
    final minutos = fecha.minute.toString().padLeft(2, '0');
    final sufijo = hora >= 12 ? 'p.m.' : 'a.m.';
    final hora12 = hora > 12 ? hora - 12 : hora;
    return '$hora12:$minutos $sufijo';
  }
}
