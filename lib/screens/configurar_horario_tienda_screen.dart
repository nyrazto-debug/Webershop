import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ConfigurarHorarioTiendaScreen extends StatefulWidget {
  final String tiendaId;

  const ConfigurarHorarioTiendaScreen({super.key, required this.tiendaId});

  @override
  State<ConfigurarHorarioTiendaScreen> createState() => _ConfigurarHorarioTiendaScreenState();
}

class _ConfigurarHorarioTiendaScreenState extends State<ConfigurarHorarioTiendaScreen> {
  final diasSemana = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];
  Map<String, Map<String, dynamic>> horario = {};

  @override
  void initState() {
    super.initState();
    cargarHorario();
  }

  Future<void> cargarHorario() async {
    final doc = await FirebaseFirestore.instance.collection('tiendas').doc(widget.tiendaId).get();
    final data = doc.data();
    if (data != null && data['horario'] != null) {
      final datosHorario = Map<String, dynamic>.from(data['horario']);
      for (final dia in diasSemana) {
        horario[dia] = {
          'disponible': datosHorario[dia]?['disponible'] ?? false,
          'inicio': datosHorario[dia]?['inicio'] ?? '09:00',
          'fin': datosHorario[dia]?['fin'] ?? '17:00',
        };
      }
    } else {
      for (final dia in diasSemana) {
        horario[dia] = {'disponible': false, 'inicio': '09:00', 'fin': '17:00'};
      }
    }
    setState(() {});
  }

  Future<void> guardarHorario() async {
    final datosAGuardar = {for (var dia in diasSemana) dia: horario[dia]};
    await FirebaseFirestore.instance.collection('tiendas').doc(widget.tiendaId).update({
      'horario': datosAGuardar,
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Horario de atención guardado correctamente')),
    );
  }

  Future<void> seleccionarHora(BuildContext context, String dia, bool esInicio) async {
    final actual = (esInicio ? horario[dia]!['inicio'] : horario[dia]!['fin']) ?? '09:00';
    final partes = actual.split(':');
    final seleccion = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: int.parse(partes[0]), minute: int.parse(partes[1])),
    );
    if (seleccion != null) {
      final nuevaHora = '${seleccion.hour.toString().padLeft(2, '0')}:${seleccion.minute.toString().padLeft(2, '0')}';
      setState(() {
        if (esInicio) {
          horario[dia]!['inicio'] = nuevaHora;
        } else {
          horario[dia]!['fin'] = nuevaHora;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Horario de atención'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
      ),
      body: horario.isEmpty
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final dia in diasSemana)
                  Card(
                    color: Colors.grey[900],
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  dia[0].toUpperCase() + dia.substring(1),
                                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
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
                                  icon: const Icon(Icons.access_time, color: Colors.amber),
                                  label: Text('Inicio: ${horario[dia]!['inicio']}', style: const TextStyle(color: Colors.white)),
                                  onPressed: () => seleccionarHora(context, dia, true),
                                ),
                                const SizedBox(width: 12),
                                TextButton.icon(
                                  icon: const Icon(Icons.access_time_filled, color: Colors.amber),
                                  label: Text('Fin: ${horario[dia]!['fin']}', style: const TextStyle(color: Colors.white)),
                                  onPressed: () => seleccionarHora(context, dia, false),
                                ),
                              ],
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
                  child: const Text('Guardar horario de tienda'),
                )
              ],
            ),
    );
  }
}
