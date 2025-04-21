import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final nombreController = TextEditingController();
  final correoController = TextEditingController();
  final telefonoController = TextEditingController();
  final contrasenaController = TextEditingController();
  final confirmarController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool cargando = false;

  void registrarTienda() async {
    final nombre = nombreController.text.trim();
    final correo = correoController.text.trim();
    final telefono = telefonoController.text.trim();
    final contrasena = contrasenaController.text.trim();
    final confirmar = confirmarController.text.trim();

    if (nombre.isEmpty || correo.isEmpty || telefono.isEmpty || contrasena.isEmpty || confirmar.isEmpty) {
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
        'uid': cred.user!.uid,
        'tipo': 'tienda',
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
        'uid': userCredential.user!.uid,
        'tipo': 'tienda',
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
                CircleAvatar(
                  backgroundImage: AssetImage('assets/logo_wbershop.png'),
                  radius: 50,
                ),
                const SizedBox(height: 30),
                campoTexto(nombreController, 'Nombre completo'),
                const SizedBox(height: 16),
                campoTexto(correoController, 'Correo electrónico'),
                const SizedBox(height: 16),
                campoTexto(telefonoController, 'Número de teléfono'),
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
                      side: BorderSide(color: Colors.amber),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(Icons.g_mobiledata, color: Colors.amber, size: 32),
                    label: Text('Registrarse con Google'),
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
                      side: BorderSide(color: Colors.white54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(Icons.apple, size: 24),
                    label: Text('Registrarse con Apple'),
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