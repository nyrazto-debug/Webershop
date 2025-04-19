import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ConfigurarHorario extends StatefulWidget {
  const ConfigurarHorario({super.key});

  @override
  State<ConfigurarHorario> createState() => _ConfigurarHorarioState();
}

class _ConfigurarHorarioState extends State<ConfigurarHorario> {
  final TextEditingController inicioController = TextEditingController();
  final TextEditingController finController = TextEditingController();
  final firestore = FirebaseFirestore.instance;
  final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

  bool cargando = false;

  void guardarHorario() async {
    final inicio = inicioController.text.trim();
    final fin = finController.text.trim();

    if (inicio.isEmpty || fin.isEmpty) {
      mostrarMensaje('Completa ambos campos');
      return;
    }

    setState(() => cargando = true);

    try {
      await firestore.collection('tiendas').doc(uid).update({
        'horario': {'inicio': inicio, 'fin': fin}
      });

      if (!mounted) return; // ← Corrección importante

      mostrarMensaje('Horario actualizado');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      mostrarMensaje('Error al guardar: $e');
    } finally {
      if (mounted) {
        setState(() => cargando = false);
      }
    }
  }

  void mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Configurar Horario'),
        backgroundColor: Colors.amber[700],
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            campoTexto(controller: inicioController, label: 'Hora de inicio (ej: 08:00 AM)'),
            const SizedBox(height: 12),
            campoTexto(controller: finController, label: 'Hora de fin (ej: 06:00 PM)'),
            const SizedBox(height: 20),
            cargando
                ? const Center(child: CircularProgressIndicator(color: Colors.amber))
                : ElevatedButton(
                    onPressed: guardarHorario,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber[700],
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Guardar horario', style: TextStyle(color: Colors.black)),
                  ),
          ],
        ),
      ),
    );
  }

  Widget campoTexto({required TextEditingController controller, required String label}) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white),
        filled: true,
        fillColor: Colors.grey[900],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      style: const TextStyle(color: Colors.white),
    );
  }
}
