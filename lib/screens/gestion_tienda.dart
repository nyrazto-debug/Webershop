import 'package:flutter/material.dart';

class GestionTienda extends StatelessWidget {
  const GestionTienda({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Gestión de Tienda'),
        backgroundColor: Colors.amber[700],
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ListView(
          children: [
            botonGestion(
              contexto: context,
              texto: 'Agregar empleado',
              ruta: '/agregar-empleado',
            ),
            const SizedBox(height: 20),
            botonGestion(
              contexto: context,
              texto: 'Agregar servicio',
              ruta: '/agregar-servicio',
            ),
            const SizedBox(height: 20),
            botonGestion(
              contexto: context,
              texto: 'Configurar horario',
              ruta: '/configurar-horario',
            ),
            const SizedBox(height: 20),
            botonGestion(
              contexto: context,
              texto: 'Ver citas agendadas',
              ruta: '/citas-tienda',
            ),
            const SizedBox(height: 20),
            botonGestion(
              contexto: context,
              texto: 'Cerrar sesión',
              ruta: '/',
            ),
          ],
        ),
      ),
    );
  }

  Widget botonGestion({
    required BuildContext contexto,
    required String texto,
    required String ruta,
  }) {
    return ElevatedButton(
      onPressed: () {
        Navigator.pushNamed(contexto, ruta);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.amber[700],
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(
        texto,
        style: const TextStyle(fontSize: 16, color: Colors.black),
      ),
    );
  }
}
