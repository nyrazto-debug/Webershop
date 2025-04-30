import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'screens/main_cliente_screen.dart';
import 'screens/seleccion_rol_screen.dart';
import 'screens/registro_cliente_screen.dart';
import 'screens/registro_tienda_screen.dart';
import 'screens/perfil_tienda_screen.dart';
import 'screens/pantalla_categorias_tienda.dart';
import 'screens/citas_tienda.dart';
import 'screens/carrito_screen.dart';
import 'screens/login_screen.dart';
import 'screens/recuperar_password_screen.dart';
import 'screens/perfil_cliente_screen.dart';
import 'screens/citas_cliente_screen.dart';
import 'screens/gestion_tienda.dart';
import 'screens/perfil_tienda_publico.dart';

// Handler para notificaciones en segundo plano
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // Puedes registrar logs aquí si quieres
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(const WbershopApp());
}

class WbershopApp extends StatefulWidget {
  const WbershopApp({super.key});

  @override
  State<WbershopApp> createState() => _WbershopAppState();
}

class _WbershopAppState extends State<WbershopApp> {
  @override
  void initState() {
    super.initState();
    _setupFCM();
  }

  void _setupFCM() async {
    final fcm = FirebaseMessaging.instance;

    NotificationSettings settings = await fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // Escuchar notificaciones en primer plano
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        // Aquí puedes mostrar un dialog o snackbar si deseas avisar manualmente
        print('Notificación recibida: ${message.notification?.title}');
      });

      // Guardar token FCM si el usuario está autenticado
      final token = await fcm.getToken();
      final user = FirebaseAuth.instance.currentUser;

      if (user != null && token != null) {
        await FirebaseFirestore.instance
            .collection('clientes')
            .doc(user.uid)
            .update({'fcmToken': token});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Wbershop',
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.black,
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const MainClienteScreen(),
        '/seleccion-rol': (context) => const SeleccionRolScreen(),
        '/registro-cliente': (context) => const RegistroClienteScreen(),
        '/registro-tienda': (context) => const RegistroTiendaScreen(),
        '/perfil-tienda': (context) => const PerfilTiendaScreen(),
        '/perfil-cliente': (context) => const PerfilClienteScreen(),
        '/explorar-tiendas': (context) => const PantallaCategoriasTienda(),
        '/citas-tienda': (context) => const CitasTienda(),
        '/carrito': (context) => const CarritoScreen(),
        '/login': (context) => const LoginScreen(),
        '/recuperar': (context) => const RecuperarContrasenaScreen(),
        '/citas-cliente': (context) => const CitasClienteScreen(),
        '/gestion-tienda': (context) => const GestionTiendaScreen(),
      },
    );
  }
}
