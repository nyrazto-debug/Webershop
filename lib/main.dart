import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'screens/home_screen.dart';
import 'screens/seleccion_rol_screen.dart';
import 'screens/registro_cliente_screen.dart';
import 'screens/registro_tienda_screen.dart';
import 'screens/perfil_tienda_screen.dart';
import 'screens/pantalla_categorias_tienda.dart';
import 'screens/citas_tienda.dart';
import 'screens/carrito_screen.dart';
import 'screens/login_screen.dart';
import 'screens/recuperar_password_screen.dart'; // ✅ Ruta actualizada y clara
import 'screens/perfil_cliente_screen.dart';
import 'screens/citas_cliente_screen.dart';
import 'screens/gestion_tienda.dart';
import 'screens/perfil_tienda_publico.dart'; // ✅ Perfil público de tienda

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
      home: const HomeScreen(),
      routes: {
        '/seleccion-rol': (context) => const SeleccionRolScreen(),
        '/registro-cliente': (context) => const RegistroClienteScreen(),
        '/registro-tienda': (context) => const RegistroTiendaScreen(),
        '/perfil-tienda': (context) => const PerfilTiendaScreen(),
        '/perfil-cliente': (context) => const PerfilClienteScreen(),
        '/explorar-tiendas': (context) => const PantallaCategoriasTienda(),
        '/citas-tienda': (context) => const CitasTienda(),
        '/carrito': (context) => CarritoScreen(),
        '/login': (context) => const LoginScreen(),
        '/recuperar': (context) => const RecuperarContrasenaScreen(), // ✅ Pantalla de recuperación real
        '/citas-cliente': (context) => const CitasClienteScreen(),
        '/gestion-tienda': (context) => const GestionTiendaScreen(),
        // '/perfil-tienda-publico': no se define directamente porque necesita parámetro
      },
    );
  }
}
