import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'screens/home_screen.dart';
import 'screens/seleccion_rol_screen.dart';
import 'screens/registro_cliente_screen.dart';
import 'screens/registro_tienda_screen.dart';
import 'screens/perfil_tienda_screen.dart';
import 'screens/explorar_tiendas_screen.dart';
import 'screens/citas_tienda.dart';
import 'screens/carrito_screen.dart';
import 'screens/login_screen.dart';
import 'screens/recuperar.dart'; // ✅ NUEVO IMPORT
import 'screens/registro_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const WbershopApp());
}

class WbershopApp extends StatelessWidget {
  const WbershopApp({super.key});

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
        '/': (context) => const HomeScreen(),
        '/seleccion-rol': (context) => const SeleccionRolScreen(),
        '/registro-cliente': (context) => const RegistroClienteScreen(),
        '/registro-tienda': (context) => const RegistroTiendaScreen(),
        '/perfil-tienda': (context) => const PerfilTiendaScreen(),
        '/explorar-tiendas': (context) => const ExplorarTiendasScreen(),
        '/citas-tienda': (context) => const CitasTienda(),
        '/carrito': (context) => const CarritoScreen(),
        '/login': (context) => const LoginScreen(),
        '/recuperar': (context) => const RecuperarPasswordScreen(), // ✅ NUEVA RUTA AGREGADA
        '/registro': (context) => const RegistroScreen(),
      },
    );
  }
}
