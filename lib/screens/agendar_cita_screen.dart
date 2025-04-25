import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wbershop/services/notificacion_service.dart';

class AgendarCitaScreen extends StatefulWidget {
  final String tiendaId;
  final String servicio;
  final String empleadoId;
  final String empleadoNombre;
  final double precio;
  final String tiendaNombre;

  const AgendarCitaScreen({
    super.key,
    required this.tiendaId,
    required this.servicio,
    required this.empleadoId,
    required this.empleadoNombre,
    required this.precio,
    required this.tiendaNombre,
  });

  @override
  State<AgendarCitaScreen> createState() => _AgendarCitaScreenState();
}

class _AgendarCitaScreenState extends State<AgendarCitaScreen> {
  DateTime? _fechaSeleccionada;
  TimeOfDay? _horaSeleccionada;
  bool _guardando = false;

  Future<void> _seleccionarFecha(BuildContext context) async {
    final DateTime? fecha = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) => Theme(data: ThemeData.dark(), child: child!),
    );
    if (fecha != null && mounted) {
      setState(() {
        _fechaSeleccionada = fecha;
      });
    }
  }

  Future<void> _seleccionarHora(BuildContext context) async {
    final TimeOfDay? hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) => Theme(data: ThemeData.dark(), child: child!),
    );

    if (hora != null && mounted) {
      final now = DateTime.now();
      final hoy = DateTime(now.year, now.month, now.day);
      if (_fechaSeleccionada != null && _fechaSeleccionada!.compareTo(hoy) == 0) {
        final selectedTime = DateTime(
          now.year,
          now.month,
          now.day,
          hora.hour,
          hora.minute,
        );
        if (selectedTime.isBefore(now)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No puedes seleccionar una hora pasada.'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
      }

      setState(() {
        _horaSeleccionada = hora;
      });
    }
  }

  Future<void> _guardarCita() async {
    if (_fechaSeleccionada == null || _horaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona una fecha y hora antes de confirmar.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes iniciar sesión para agendar una cita.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final fecha = DateFormat('yyyy-MM-dd').format(_fechaSeleccionada!);
    final hora = _horaSeleccionada!.format(context);

    final cita = {
      'fecha': fecha,
      'hora': hora,
      'servicio': widget.servicio,
      'clienteId': user.uid,
      'clienteNombre': user.displayName ?? '',
      'empleadoId': widget.empleadoId,
      'empleadoNombre': widget.empleadoNombre,
      'tiendaId': widget.tiendaId,
      'tiendaNombre': widget.tiendaNombre,
      'precio': widget.precio,
      'estado': 'pendiente',
      'creadoEn': FieldValue.serverTimestamp(),
    };

    try {
      setState(() => _guardando = true);

      await FirebaseFirestore.instance.collection('citas').add(cita);

      await NotificacionService.enviarNotificacion(
        tiendaId: widget.tiendaId,
        mensaje: 'Nueva cita agendada para el servicio "${widget.servicio}" el $fecha a las $hora.',
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cita agendada exitosamente'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al agendar la cita: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fechaTexto = _fechaSeleccionada != null
        ? DateFormat('EEEE dd MMMM', 'es_ES').format(_fechaSeleccionada!)
        : 'Selecciona una fecha';

    final horaTexto = _horaSeleccionada != null
        ? _horaSeleccionada!.format(context)
        : 'Selecciona una hora';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Agendar cita'),
        backgroundColor: Colors.amber[700],
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Servicio: ${widget.servicio}', style: const TextStyle(color: Colors.white, fontSize: 18)),
            const SizedBox(height: 30),

            const Text('Fecha', style: TextStyle(color: Colors.amber, fontSize: 16)),
            TextButton.icon(
              onPressed: () => _seleccionarFecha(context),
              icon: const Icon(Icons.calendar_today, color: Colors.white70),
              label: Text(fechaTexto, style: const TextStyle(color: Colors.white70)),
            ),

            const SizedBox(height: 20),

            const Text('Hora', style: TextStyle(color: Colors.amber, fontSize: 16)),
            TextButton.icon(
              onPressed: () => _seleccionarHora(context),
              icon: const Icon(Icons.access_time, color: Colors.white70),
              label: Text(horaTexto, style: const TextStyle(color: Colors.white70)),
            ),

            const Spacer(),

            _guardando
                ? const Center(child: CircularProgressIndicator(color: Colors.amber))
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _guardarCita,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Confirmar cita', style: TextStyle(color: Colors.black)),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
