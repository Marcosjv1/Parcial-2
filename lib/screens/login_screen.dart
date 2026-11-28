import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/historial_service.dart';
import '../services/primer_uso_service.dart';
import '../tema.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _verificando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _desbloquear());
  }

  Future<void> _desbloquear() async {
    if (_verificando) return;
    setState(() {
      _verificando = true;
      _error = null;
    });

    try {
      final ok = await AuthService.autenticar();
      if (!mounted) return;
      if (ok) {
        HistorialService.registrar('Inicio de sesión con huella');
        final yaVista = await PrimerUsoService.yaVioBienvenida();
        if (!mounted) return;
        if (yaVista) {
          Navigator.pushReplacementNamed(context, '/inicio');
        } else {
          Navigator.pushReplacementNamed(context, '/bienvenida', arguments: true);
        }
        return;
      }
      setState(() => _error = 'No se pudo verificar tu identidad');
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _verificando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: azulApp,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/images/logo.png', width: 140, height: 140),
              const SizedBox(height: 16),
              const Text(
                'ReportaCalle',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Reporta baches, lámparas apagadas, basura y fugas de tu ciudad.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
              const SizedBox(height: 32),
              const Text(
                'Pon tu huella para entrar',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              if (_error != null) ...[
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFFFCDD2)),
                ),
                const SizedBox(height: 12),
              ],
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: azulApp,
                ),
                onPressed: _verificando ? null : _desbloquear,
                icon: const Icon(Icons.fingerprint),
                label: Text(_verificando ? 'Verificando...' : 'Entrar con huella'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
