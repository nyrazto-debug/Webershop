import 'package:flutter/material.dart';

class SeleccionRolScreen extends StatelessWidget {
  const SeleccionRolScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Selecciona tu Rol'),
        backgroundColor: Colors.amber[700],
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                  backgroundImage: AssetImage('assets/logo_wbershop.png'),
                  radius: 50,
                ),
                const SizedBox(height: 32),

                const Text(
                  '¿Cómo deseas registrarte?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                const Text(
                  'Elige si deseas explorar y agendar servicios como cliente o administrar tu propio perfil de tienda.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 40),

                BotonRol(
                  texto: 'Como Cliente',
                  onTap: () => Navigator.pushNamed(context, '/registro-cliente'),
                ),
                const SizedBox(height: 20),
                BotonRol(
                  texto: 'Como Tienda',
                  onTap: () => Navigator.pushNamed(context, '/registro-tienda'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BotonRol extends StatelessWidget {
  final String texto;
  final VoidCallback onTap;

  const BotonRol({super.key, required this.texto, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.amber,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 5,
        ),
        onPressed: onTap,
        child: Text(texto),
      ),
    );
  }
}
