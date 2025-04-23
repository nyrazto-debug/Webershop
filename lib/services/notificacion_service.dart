import 'package:cloud_firestore/cloud_firestore.dart';

class NotificacionService {
  static Future<void> enviarNotificacion({
    required String tiendaId,
    required String mensaje,
  }) async {
    final ref = FirebaseFirestore.instance
        .collection('tiendas')
        .doc(tiendaId)
        .collection('notificaciones');

    await ref.add({
      'mensaje': mensaje,
      'leido': false,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}
