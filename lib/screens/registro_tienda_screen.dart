import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class RegistroTiendaScreen extends StatefulWidget {
  const RegistroTiendaScreen({super.key});

  @override
  State<RegistroTiendaScreen> createState() => _RegistroTiendaScreenState();
}

class _RegistroTiendaScreenState extends State<RegistroTiendaScreen> {
  final nombreController = TextEditingController();
  final correoController = TextEditingController();
  final telefonoController = TextEditingController();
  final ubicacionController = TextEditingController();
  final contrasenaController = TextEditingController();
  final confirmarController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool cargando = false;
  String? categoriaSeleccionada;

  final List<String> categorias = [
    'Barberías',
    'Salones',
    'Veterinarias',
    'Tatuadores',
    'Clínicas',
    'Spas',
    'Agregar nueva categoría...'
  ];

  Future<void> agregarNuevaCategoria() async {
    String nuevaCategoria = '';
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Nueva categoría', style: TextStyle(color: Colors.white)),
        content: TextField(
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Ej. Peluquería móvil',
            hintStyle: TextStyle(color: Colors.white54),
          ),
          onChanged: (valor) => nuevaCategoria = valor.trim(),
        ),
        actions: [
          TextButton(
            child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text('Guardar', style: TextStyle(color: Colors.amber)),
            onPressed: () {
              if (nuevaCategoria.isNotEmpty) {
                Navigator.pop(context, nuevaCategoria);
              }
            },
          ),
        ],
      ),
    ).then((resultado) async {
      if (resultado != null && resultado is String) {
        setState(() {
          categorias.insert(categorias.length - 1, resultado);
          categoriaSeleccionada = resultado;
        });
        await _firestore.collection('categorias').doc(resultado).set({'nombre': resultado});
      }
    });
  }

  void registrarTienda() async {
    final nombre = nombreController.text.trim();
    final correo = correoController.text.trim();
    final telefono = telefonoController.text.trim();
    final ubicacion = ubicacionController.text.trim();
    final contrasena = contrasenaController.text.trim();
    final confirmar = confirmarController.text.trim();

    if (nombre.isEmpty || correo.isEmpty || telefono.isEmpty || ubicacion.isEmpty || contrasena.isEmpty || confirmar.isEmpty || categoriaSeleccionada == null) {
      mostrarMensaje('Todos los campos son obligatorios');
      return;
    }

    if (contrasena != confirmar) {
      mostrarMensaje('Las contraseñas no coinciden');
      return;
    }

    setState(() => cargando = true);

    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: correo,
        password: contrasena,
      );

      await _firestore.collection('tiendas').doc(cred.user!.uid).set({
        'nombre': nombre,
        'correo': correo,
        'telefono': telefono,
        'direccion': ubicacion,
        'categoria': categoriaSeleccionada!.trim(), // ✅ Corregido: sin toLowerCase
        'uid': cred.user!.uid,
        'tipo': 'tienda',
        'logoUrl': '',
      });

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/perfil-tienda');
    } catch (e) {
      mostrarMensaje('Error al registrar: $e');
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  Future<void> registrarConGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      await _firestore.collection('tiendas').doc(userCredential.user!.uid).set({
        'nombre': userCredential.user!.displayName ?? '',
        'correo': userCredential.user!.email ?? '',
        'telefono': '',
        'direccion': '',
        'categoria': '',
        'uid': userCredential.user!.uid,
        'tipo': 'tienda',
        'logoUrl': '',
      });

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/perfil-tienda');
    } catch (e) {
      mostrarMensaje('Error con Google: $e');
    }
  }

  void mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 40),
                const CircleAvatar(
                  backgroundImage: AssetImage('assets/logo_wbershop.png'),
                  radius: 50,
                ),
                const SizedBox(height: 30),
                campoTexto(nombreController, 'Nombre de la tienda'),
                const SizedBox(height: 16),
                campoTexto(correoController, 'Correo electrónico'),
                const SizedBox(height: 16),
                campoTexto(telefonoController, 'Número de teléfono'),
                const SizedBox(height: 16),
                campoTexto(ubicacionController, 'Dirección de la tienda'),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: categoriaSeleccionada,
                  items: categorias.map((categoria) {
                    return DropdownMenuItem(
                      value: categoria,
                      child: Text(categoria),
                    );
                  }).toList(),
                  onChanged: (valor) async {
                    if (valor == 'Agregar nueva categoría...') {
                      await agregarNuevaCategoria();
                    } else {
                      setState(() => categoriaSeleccionada = valor);
                    }
                  },
                  dropdownColor: Colors.grey[900],
                  decoration: InputDecoration(
                    labelText: 'Categoría',
                    labelStyle: const TextStyle(color: Colors.white),
                    filled: true,
                    fillColor: Colors.grey[900],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 16),
                campoTexto(contrasenaController, 'Contraseña', esPassword: true),
                const SizedBox(height: 16),
                campoTexto(confirmarController, 'Confirmar contraseña', esPassword: true),
                const SizedBox(height: 24),
                cargando
                    ? const CircularProgressIndicator(color: Colors.amber)
                    : SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: registrarTienda,
                          child: const Text('Registrarse'),
                        ),
                      ),
                const SizedBox(height: 16),
                Row(
                  children: const [
                    Expanded(child: Divider(color: Colors.white24)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text("o", style: TextStyle(color: Colors.white70)),
                    ),
                    Expanded(child: Divider(color: Colors.white24)),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.amber),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.g_mobiledata, color: Colors.amber, size: 32),
                    label: const Text('Registrarse con Google'),
                    onPressed: registrarConGoogle,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.apple, size: 24),
                    label: const Text('Registrarse con Apple'),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Función de Apple no implementada')),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  '¿Ya tienes cuenta?',
                  style: TextStyle(color: Colors.white70),
                ),
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/login'),
                  child: const Text(
                    'Inicia sesión aquí',
                    style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget campoTexto(TextEditingController controller, String label, {bool esPassword = false}) {
    return TextField(
      controller: controller,
      obscureText: esPassword,
      decoration: InputDecoration(
        hintText: label,
        hintStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.grey[850],
        suffixIcon: esPassword ? const Icon(Icons.visibility_off, color: Colors.white54) : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      style: const TextStyle(color: Colors.white),
    );
  }
}
