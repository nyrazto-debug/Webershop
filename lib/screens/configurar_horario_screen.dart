import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ConfigurarHorarioScreen extends StatefulWidget {
  const ConfigurarHorarioScreen({super.key});

  @override
  State<ConfigurarHorarioScreen> createState() => _ConfigurarHorarioScreenState();
}

class _ConfigurarHorarioScreenState extends State<ConfigurarHorarioScreen> {
  final uid = FirebaseAuth.instance.currentUser!.uid;
  final diasSemana = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];

  Map<String, Map<String, String>> horario = {};
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarHorario();
  }

  Future<void> cargarHorario() async {
    final doc = await FirebaseFirestore.instance.collection('tiendas').doc(uid).get();
    final data = doc.data();
    if (data != null && data.containsKey('horario')) {
      for (final dia in diasSemana) {
        final diaData = data['horario'][dia];
        horario[dia] = {
          'inicio': diaData['inicio'] ?? '09:00',
          'fin': diaData['fin'] ?? '17:00',
        };
      }
    } else {
      for (final dia in diasSemana) {
        horario[dia] = {'inicio': '09:00', 'fin': '17:00'};
      }
    }
    setState(() => cargando = false);
  }

  Future<void> seleccionarHora(BuildContext context, String dia, bool esInicio) async {
    final horaActual = (esInicio ? horario[dia]!['inicio'] : horario[dia]!['fin']) ?? '09:00';
    final partes = horaActual.split(':');
    final timeOfDay = TimeOfDay(hour: int.parse(partes[0]), minute: int.parse(partes[1]));

    final seleccion = await showTimePicker(
      context: context,
      initialTime: timeOfDay,
    );

    if (seleccion != null) {
      final horaStr = '${seleccion.hour.toString().padLeft(2, '0')}:${seleccion.minute.toString().padLeft(2, '0')}';
      setState(() {
        if (esInicio) {
          horario[dia]!['inicio'] = horaStr;
        } else {
          horario[dia]!['fin'] = horaStr;
        }
      });
    }
  }

  Future<void> guardarHorario() async {
    await FirebaseFirestore.instance.collection('tiendas').doc(uid).update({
      'horario': horario,
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Horario de tienda actualizado')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
        title: const Text('Horario de tienda'),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final dia in diasSemana)
                  Card(
                    color: Colors.grey[900],
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(
                        dia[0].toUpperCase() + dia.substring(1),
                        style: const TextStyle(color: Colors.amber, fontSize: 18),
                      ),
                      subtitle: Row(
                        children: [
                          TextButton.icon(
                            icon: const Icon(Icons.access_time, color: Colors.amber),
                            label: Text('Inicio: ${horario[dia]!['inicio']}',
                                style: const TextStyle(color: Colors.white)),
                            onPressed: () => seleccionarHora(context, dia, true),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.access_time_filled, color: Colors.amber),
                            label: Text('Fin: ${horario[dia]!['fin']}',
                                style: const TextStyle(color: Colors.white)),
                            onPressed: () => seleccionarHora(context, dia, false),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: guardarHorario,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Guardar horarios'),
                )
              ],
            ),
    );
  }
}