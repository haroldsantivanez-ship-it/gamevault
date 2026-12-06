import 'package:flutter/material.dart';

import 'controllers/juego_controller.dart';
import 'core/tema.dart';
import 'screens/form_screen.dart';
import 'screens/home_screen.dart';
import 'screens/servidor_screen.dart';

void main() => runApp(const GameVaultApp());

class GameVaultApp extends StatefulWidget {
  const GameVaultApp({super.key});

  @override
  State<GameVaultApp> createState() => _GameVaultAppState();
}

class _GameVaultAppState extends State<GameVaultApp> {
  // Un solo controlador para toda la app
  final JuegoController controller = JuegoController();

  @override
  void initState() {
    super.initState();
    controller.cargar(); // GET /api/juegos al abrir la app
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GameVault',
      theme: Tema.oscuro(),
      home: Inicio(controller: controller),
    );
  }
}

/// Contenedor principal con la barra de navegación flotante
class Inicio extends StatefulWidget {
  final JuegoController controller;
  const Inicio({super.key, required this.controller});

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  int _pestana = 0;

  Future<void> _nuevoJuego() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FormScreen(controller: widget.controller)),
    );
    if (ok == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Juego agregado al catálogo')),
      );
      setState(() => _pestana = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _pestana,
        children: [
          HomeScreen(controller: widget.controller),
          ServidorScreen(controller: widget.controller),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(40, 0, 40, 12),
          child: Container(
            height: 66,
            decoration: BoxDecoration(
              color: Tema.panel.withOpacity(0.96),
              borderRadius: BorderRadius.circular(33),
              border: Border.all(color: Tema.linea),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.45), blurRadius: 24, offset: const Offset(0, 8)),
              ],
            ),
            child: Row(
              children: [
                _ItemNav(
                  icono: Icons.grid_view_rounded,
                  texto: 'Catálogo',
                  activo: _pestana == 0,
                  onTap: () => setState(() => _pestana = 0),
                ),
                // botón central para crear (POST)
                GestureDetector(
                  onTap: _nuevoJuego,
                  child: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: Tema.magenta,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Tema.magenta.withOpacity(0.55), blurRadius: 18),
                      ],
                    ),
                    child: const Icon(Icons.add_rounded, color: Tema.noche, size: 30),
                  ),
                ),
                _ItemNav(
                  icono: Icons.dns_rounded,
                  texto: 'Servidor',
                  activo: _pestana == 1,
                  onTap: () => setState(() => _pestana = 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemNav extends StatelessWidget {
  final IconData icono;
  final String texto;
  final bool activo;
  final VoidCallback onTap;
  const _ItemNav({required this.icono, required this.texto, required this.activo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = activo ? Tema.texto : Tema.suave;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, color: color, size: 22),
            const SizedBox(height: 3),
            Text(texto, style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: activo ? 16 : 0,
              height: 3,
              decoration: BoxDecoration(
                color: Tema.magenta,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
