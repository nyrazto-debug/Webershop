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

  final Map<String, TimeOfDay?> horasInicio = {};
  final Map<String, TimeOfDay?> horasFin = {};
  bool cargando = true;

  final dias = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  @override
  void initState() {
    super.initState();
    cargarHorarios();
  }

  Future<void> cargarHorarios() async {
    final doc = await FirebaseFirestore.instance.collection('tiendas').doc(uid).get();
    if (doc.exists && doc.data()?['horario'] != null) {
      final data = Map<String, dynamic>.from(doc['horario']);
      for (var dia in dias) {
        if (data[dia] != null) {
          final h = data[dia];
          horasInicio[dia] = _parseTime(h['inicio']);
          horasFin[dia] = _parseTime(h['fin']);
        }
      }
    }

    // Si no tiene horario, se inicializa con horarios por defecto
    for (var dia in dias) {
      horasInicio.putIfAbsent(dia, () => const TimeOfDay(hour: 9, minute: 0));
      horasFin.putIfAbsent(dia, () => const TimeOfDay(hour: 17, minute: 0));
    }

    setState(() => cargando = false);
  }

  TimeOfDay _parseTime(String time) {
    final parts = time.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  Future<void> seleccionarHora(String dia, bool esInicio) async {
    final horaActual = esInicio ? horasInicio[dia]! : horasFin[dia]!;

    final nuevaHora = await showTimePicker(
      context: context,
      initialTime: horaActual,
      builder: (context, child) => Theme(data: ThemeData.dark(), child: child!),
    );

    if (nuevaHora != null) {
      setState(() {
        if (esInicio) {
          horasInicio[dia] = nuevaHora;
        } else {
          horasFin[dia] = nuevaHora;
        }
      });
    }
  }

  Future<void> guardarHorarios() async {
    final Map<String, Map<String, String>> horarios = {};

    for (var dia in dias) {
      final inicio = horasInicio[dia];
      final fin = horasFin[dia];

      if (inicio != null && fin != null) {
        horarios[dia] = {
          'inicio': '${inicio.hour.toString().padLeft(2, '0')}:${inicio.minute.toString().padLeft(2, '0')}',
          'fin': '${fin.hour.toString().padLeft(2, '0')}:${fin.minute.toString().padLeft(2, '0')}',
        };
      }
    }

    await FirebaseFirestore.instance.collection('tiendas').doc(uid).update({'horario': horarios});

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Horario guardado correctamente')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.amber)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Configurar Horario'),
        backgroundColor: Colors.amber[700],
        foregroundColor: Colors.black,
      ),
      body: ListView.builder(
        itemCount: dias.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final dia = dias[index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(dia, style: const TextStyle(color: Colors.amber, fontSize: 16)),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => seleccionarHora(dia, true),
                      child: Text(
                        horasInicio[dia]!.format(context),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  const Text('-', style: TextStyle(color: Colors.white)),
                  Expanded(
                    child: TextButton(
                      onPressed: () => seleccionarHora(dia, false),
                      child: Text(
                        horasFin[dia]!.format(context),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(color: Colors.white24),
            ],
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: guardarHorarios,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: const Text('Guardar horario'),
        ),
      ),
    );
  }
}
