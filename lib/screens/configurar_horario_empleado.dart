import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ConfigurarHorarioEmpleadoScreen extends StatefulWidget {
  final String empleadoId;
  final String nombreEmpleado;

  const ConfigurarHorarioEmpleadoScreen({
    super.key,
    required this.empleadoId,
    required this.nombreEmpleado,
  });

  @override
  State<ConfigurarHorarioEmpleadoScreen> createState() =>
      _ConfigurarHorarioEmpleadoScreenState();
}

class _ConfigurarHorarioEmpleadoScreenState
    extends State<ConfigurarHorarioEmpleadoScreen> {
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

  Map<String, Map<String, dynamic>> horario = {};

  @override
  void initState() {
    super.initState();
    cargarHorario();
  }

  Future<void> cargarHorario() async {
    for (String dia in diasSemana) {
      final doc = await FirebaseFirestore.instance
          .collection('tiendas')
          .doc(uid)
          .collection('empleados')
          .doc(widget.empleadoId)
          .collection('horario')
          .doc(dia)
          .get();

      horario[dia] = {
        'disponible': doc['disponible'] ?? false,
        'inicio': doc['inicio'] ?? '09:00',
        'fin': doc['fin'] ?? '17:00',
      };
    }

    setState(() {});
  }

  Future<void> guardarHorario() async {
    final Map<String, dynamic> horarioCompleto = {};

    for (String dia in diasSemana) {
      final diaData = horario[dia]!;

      // Guardar subdocumento por día (como antes)
      await FirebaseFirestore.instance
          .collection('tiendas')
          .doc(uid)
          .collection('empleados')
          .doc(widget.empleadoId)
          .collection('horario')
          .doc(dia)
          .set({
        'disponible': diaData['disponible'],
        'inicio': diaData['inicio'],
        'fin': diaData['fin'],
      });

      // Si está disponible, agregarlo al campo horario del documento principal
      if (diaData['disponible'] == true) {
        horarioCompleto[dia[0].toUpperCase() + dia.substring(1)] = {
          'inicio': diaData['inicio'],
          'fin': diaData['fin'],
        };
      }
    }

    // Guardar el campo "horario" en el documento principal del empleado
    await FirebaseFirestore.instance
        .collection('empleados')
        .doc(widget.empleadoId)
        .update({
      'horario': horarioCompleto,
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Horario guardado correctamente')),
    );
  }

  Future<void> seleccionarHora(
      BuildContext context, String dia, bool esInicio) async {
    final horaActual =
        (esInicio ? horario[dia]!['inicio'] : horario[dia]!['fin']) ?? '09:00';
    final partes = horaActual.split(':');
    final timeOfDay = TimeOfDay(
        hour: int.parse(partes[0]), minute: int.parse(partes[1]));

    final seleccion = await showTimePicker(
      context: context,
      initialTime: timeOfDay,
    );

    if (seleccion != null) {
      final horaStr =
          '${seleccion.hour.toString().padLeft(2, '0')}:${seleccion.minute.toString().padLeft(2, '0')}';
      setState(() {
        if (esInicio) {
          horario[dia]!['inicio'] = horaStr;
        } else {
          horario[dia]!['fin'] = horaStr;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Horario de ${widget.nombreEmpleado}'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
      ),
      body: horario.isEmpty
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (String dia in diasSemana)
                  Card(
                    color: Colors.grey[900],
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  dia[0].toUpperCase() + dia.substring(1),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              Switch(
                                value: horario[dia]!['disponible'],
                                activeColor: Colors.amber,
                                onChanged: (valor) {
                                  setState(() {
                                    horario[dia]!['disponible'] = valor;
                                  });
                                },
                              ),
                            ],
                          ),
                          if (horario[dia]!['disponible'])
                            Row(
                              children: [
                                TextButton.icon(
                                  icon: const Icon(Icons.access_time,
                                      color: Colors.amber),
                                  label: Text(
                                      'Inicio: ${horario[dia]!['inicio']}',
                                      style: const TextStyle(
                                          color: Colors.white)),
                                  onPressed: () =>
                                      seleccionarHora(context, dia, true),
                                ),
                                const SizedBox(width: 12),
                                TextButton.icon(
                                  icon: const Icon(Icons.access_time_filled,
                                      color: Colors.amber),
                                  label: Text('Fin: ${horario[dia]!['fin']}',
                                      style: const TextStyle(
                                          color: Colors.white)),
                                  onPressed: () =>
                                      seleccionarHora(context, dia, false),
                                ),
                              ],
                            )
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
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Guardar horarios'),
                )
              ],
            ),
    );
  }
}
