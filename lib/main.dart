import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/seleccion_rol_screen.dart';
import 'screens/registro_cliente_screen.dart';
import 'screens/registro_tienda_screen.dart';
import 'screens/perfil_tienda.dart';
import 'screens/explorar_tiendas_screen.dart';
import 'screens/citas_tienda.dart';

void main() {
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
        '/perfil-tienda': (context) => const PerfilTienda(),
        '/explorar-tiendas': (context) => const ExplorarTiendasScreen(),
        '/citas-tienda': (context) => const CitasTienda(),
      },
    );
  }
}
