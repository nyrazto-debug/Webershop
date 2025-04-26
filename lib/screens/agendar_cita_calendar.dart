import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wbershop/services/notificacion_service.dart';

class AgendarCitaCalendarScreen extends StatefulWidget {
  final String tiendaId;
  final String empleadoId;
  final String servicio;
  final int duracion;

  const AgendarCitaCalendarScreen({
    super.key,
    required this.tiendaId,
    required this.empleadoId,
    required this.servicio,
    required this.duracion,
  });

  @override
  State<AgendarCitaCalendarScreen> createState() => _AgendarCitaCalendarScreenState();
}

class _AgendarCitaCalendarScreenState extends State<AgendarCitaCalendarScreen> {
  DateTime _fechaSeleccionada = DateTime.now();
  List<String> _horasDisponibles = [];
  String? _horaSeleccionada;

  @override
  void initState() {
    super.initState();
    _cargarHorasDisponibles();
  }

  void _cargarHorasDisponibles() async {
    final nombresDias = {
      'Monday': 'lunes',
      'Tuesday': 'martes',
      'Wednesday': 'miércoles',
      'Thursday': 'jueves',
      'Friday': 'viernes',
      'Saturday': 'sábado',
      'Sunday': 'domingo',
    };
    final diaEnIngles = DateFormat('EEEE').format(_fechaSeleccionada);
    final diaSemana = nombresDias[diaEnIngles] ?? '';

    final docHorario = await FirebaseFirestore.instance
        .collection('tiendas')
        .doc(widget.tiendaId)
        .collection('empleados')
        .doc(widget.empleadoId)
        .collection('horario')
        .doc(diaSemana)
        .get();

    if (!docHorario.exists || !(docHorario['disponible'] ?? false)) {
      setState(() => _horasDisponibles = []);
      return;
    }

    final inicio = docHorario['inicio'];
    final fin = docHorario['fin'];

    if (inicio == null || fin == null) {
      setState(() => _horasDisponibles = []);
      return;
    }

    final format = DateFormat("HH:mm");
    final horaInicio = format.parse(inicio);
    final horaFin = format.parse(fin);

    final citasSnapshot = await FirebaseFirestore.instance
        .collection('tiendas')
        .doc(widget.tiendaId)
        .collection('empleados')
        .doc(widget.empleadoId)
        .collection('citas')
        .where('fecha', isEqualTo: DateFormat('yyyy-MM-dd').format(_fechaSeleccionada))
        .get();

    final horasOcupadas = citasSnapshot.docs.map((doc) => doc['hora'] as String).toSet();

    List<String> disponibles = [];
    DateTime actual = horaInicio;
    while (actual.isBefore(horaFin)) {
      final horaStr = format.format(actual);
      if (!horasOcupadas.contains(horaStr)) {
        disponibles.add(horaStr);
      }
      actual = actual.add(Duration(minutes: widget.duracion));
    }

    setState(() => _horasDisponibles = disponibles);
  }

  void _agendarCita() async {
    if (_horaSeleccionada == null) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Debes iniciar sesión.")),
      );
      return;
    }

    final clienteDoc = await FirebaseFirestore.instance
        .collection('clientes')
        .doc(user.uid)
        .get();
    final clienteNombre = clienteDoc.data()?['nombre'] ?? 'Cliente';

    final tiendaDoc = await FirebaseFirestore.instance
        .collection('tiendas')
        .doc(widget.tiendaId)
        .get();
    final tiendaNombre = tiendaDoc.data()?['nombre'] ?? 'Tienda';

    final empleadoDoc = await FirebaseFirestore.instance
        .collection('tiendas')
        .doc(widget.tiendaId)
        .collection('empleados')
        .doc(widget.empleadoId)
        .get();
    final empleadoNombre = empleadoDoc.data()?['nombre'] ?? 'Empleado';

    final servicioDoc = await FirebaseFirestore.instance
        .collection('tiendas')
        .doc(widget.tiendaId)
        .collection('empleados')
        .doc(widget.empleadoId)
        .collection('servicios')
        .where('nombre', isEqualTo: widget.servicio)
        .limit(1)
        .get();

    if (servicioDoc.docs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Servicio no encontrado.")),
      );
      return;
    }

    final precio = servicioDoc.docs.first.data()['precio'] ?? 0;

    final cita = {
      'tiendaId': widget.tiendaId,
      'tiendaNombre': tiendaNombre,
      'empleadoId': widget.empleadoId,
      'empleadoNombre': empleadoNombre, // 🔹 Nuevo campo agregado
      'clienteId': user.uid,
      'clienteNombre': clienteNombre,
      'servicio': widget.servicio,
      'fecha': DateFormat('yyyy-MM-dd').format(_fechaSeleccionada),
      'hora': _horaSeleccionada,
      'duracion': widget.duracion,
      'precio': precio,
      'estado': 'pendiente',
      'creadoEn': FieldValue.serverTimestamp(),
    };

    await FirebaseFirestore.instance
        .collection('citas') // 🔹 Aseguramos guardar en la colección global de citas
        .add(cita);

    await FirebaseFirestore.instance
        .collection('tiendas')
        .doc(widget.tiendaId)
        .collection('empleados')
        .doc(widget.empleadoId)
        .collection('citas')
        .add(cita);

    await NotificacionService.enviarNotificacion(
      tiendaId: widget.tiendaId,
      mensaje:
          'Nueva cita: $clienteNombre reservó "$widget.servicio" con $empleadoNombre para el ${DateFormat('yyyy-MM-dd').format(_fechaSeleccionada)} a las $_horaSeleccionada.',
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Cita agendada con éxito")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Seleccionar cita'),
        backgroundColor: Colors.amber,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          CalendarDatePicker(
            initialDate: _fechaSeleccionada,
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 30)),
            onDateChanged: (date) {
              setState(() {
                _fechaSeleccionada = date;
                _horaSeleccionada = null;
              });
              _cargarHorasDisponibles();
            },
          ),
          const SizedBox(height: 20),
          const Text('Horas disponibles:',
              style: TextStyle(color: Colors.white, fontSize: 18)),
          const SizedBox(height: 10),
          if (_horasDisponibles.isEmpty)
            const Text('No hay horarios disponibles',
                style: TextStyle(color: Colors.white70))
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _horasDisponibles.map((hora) {
                final esSeleccionada = hora == _horaSeleccionada;
                return ChoiceChip(
                  label: Text(hora),
                  selected: esSeleccionada,
                  onSelected: (_) => setState(() => _horaSeleccionada = hora),
                  selectedColor: Colors.amber,
                  labelStyle: TextStyle(
                      color: esSeleccionada ? Colors.black : Colors.white),
                  backgroundColor: Colors.grey[800],
                );
              }).toList(),
            ),
          const Spacer(),
          if (_horaSeleccionada != null)
            ElevatedButton(
              onPressed: _agendarCita,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              ),
              child: const Text('Confirmar cita'),
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
