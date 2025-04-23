import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SeleccionarHorarioScreen extends StatefulWidget {
  final String tiendaId;
  final String empleadoId;
  final String servicioId;
  final String nombreServicio;
  final int duracionMinutos;
  final double precio;

  const SeleccionarHorarioScreen({
    super.key,
    required this.tiendaId,
    required this.empleadoId,
    required this.servicioId,
    required this.nombreServicio,
    required this.duracionMinutos,
    required this.precio,
  });

  @override
  State<SeleccionarHorarioScreen> createState() => _SeleccionarHorarioScreenState();
}

class _SeleccionarHorarioScreenState extends State<SeleccionarHorarioScreen> {
  DateTime fechaSeleccionada = DateTime.now();
  List<String> horasDisponibles = [];
  bool cargando = false;

  @override
  void initState() {
    super.initState();
    cargarHoras();
  }

  Future<void> cargarHoras() async {
    setState(() => cargando = true);
    horasDisponibles.clear();

    final String dia = obtenerNombreDia(fechaSeleccionada.weekday);
    final docHorario = await FirebaseFirestore.instance
        .collection('tiendas')
        .doc(widget.tiendaId)
        .collection('empleados')
        .doc(widget.empleadoId)
        .collection('horario')
        .doc(dia)
        .get();

    if (!docHorario.exists || !(docHorario['disponible'] ?? false)) {
      setState(() => cargando = false);
      return;
    }

    final inicio = _horaToTimeOfDay(docHorario['inicio']);
    final fin = _horaToTimeOfDay(docHorario['fin']);

    // Cargar citas ya ocupadas
    final snapshotCitas = await FirebaseFirestore.instance
        .collection('tiendas')
        .doc(widget.tiendaId)
        .collection('empleados')
        .doc(widget.empleadoId)
        .collection('citas')
        .where('fecha', isEqualTo: DateFormat('yyyy-MM-dd').format(fechaSeleccionada))
        .get();

    final citasOcupadas = snapshotCitas.docs.map((e) => e['hora']).toSet();

    // Generar slots disponibles
    TimeOfDay horaActual = inicio;
    while (_compararHoras(horaActual, fin) < 0) {
      final horaStr = _formatearHora(horaActual);
      if (!citasOcupadas.contains(horaStr)) {
        horasDisponibles.add(horaStr);
      }
      horaActual = _sumarMinutos(horaActual, widget.duracionMinutos);
    }

    setState(() => cargando = false);
  }

  Future<void> agendarCita(String hora) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final citaData = {
      'clienteId': user.uid,
      'fecha': DateFormat('yyyy-MM-dd').format(fechaSeleccionada),
      'hora': hora,
      'servicioId': widget.servicioId,
      'servicio': widget.nombreServicio,
      'duracion': widget.duracionMinutos,
      'precio': widget.precio,
      'estado': 'pendiente',
    };

    await FirebaseFirestore.instance
        .collection('tiendas')
        .doc(widget.tiendaId)
        .collection('empleados')
        .doc(widget.empleadoId)
        .collection('citas')
        .add(citaData);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cita agendada con éxito')),
    );
    Navigator.popUntil(context, ModalRoute.withName('/'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Selecciona el horario'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Fecha
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('EEEE, dd MMMM', 'es').format(fechaSeleccionada),
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                ),
                IconButton(
                  icon: const Icon(Icons.calendar_today, color: Colors.amber),
                  onPressed: () async {
                    final seleccion = await showDatePicker(
                      context: context,
                      initialDate: fechaSeleccionada,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                      locale: const Locale('es', 'ES'),
                    );
                    if (seleccion != null) {
                      setState(() => fechaSeleccionada = seleccion);
                      cargarHoras();
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            cargando
                ? const CircularProgressIndicator(color: Colors.amber)
                : horasDisponibles.isEmpty
                    ? const Text(
                        'No hay horarios disponibles para esta fecha',
                        style: TextStyle(color: Colors.white54),
                      )
                    : Expanded(
                        child: ListView.builder(
                          itemCount: horasDisponibles.length,
                          itemBuilder: (context, index) {
                            final hora = horasDisponibles[index];
                            return Card(
                              color: Colors.grey[900],
                              child: ListTile(
                                title: Text(hora, style: const TextStyle(color: Colors.white)),
                                trailing: const Icon(Icons.check_circle, color: Colors.amber),
                                onTap: () => agendarCita(hora),
                              ),
                            );
                          },
                        ),
                      ),
          ],
        ),
      ),
    );
  }

  String obtenerNombreDia(int weekday) {
    const dias = [
      'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'
    ];
    return dias[weekday - 1];
  }

  TimeOfDay _horaToTimeOfDay(String hora) {
    final partes = hora.split(':');
    return TimeOfDay(hour: int.parse(partes[0]), minute: int.parse(partes[1]));
  }

  TimeOfDay _sumarMinutos(TimeOfDay hora, int minutos) {
    final totalMin = hora.hour * 60 + hora.minute + minutos;
    return TimeOfDay(hour: totalMin ~/ 60, minute: totalMin % 60);
  }

  int _compararHoras(TimeOfDay a, TimeOfDay b) {
    return (a.hour * 60 + a.minute) - (b.hour * 60 + b.minute);
  }

  String _formatearHora(TimeOfDay hora) {
    final h = hora.hour.toString().padLeft(2, '0');
    final m = hora.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
