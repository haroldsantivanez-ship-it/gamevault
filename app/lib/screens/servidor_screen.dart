import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../controllers/juego_controller.dart';
import '../core/tema.dart';
import '../services/juego_api.dart';

/// SERVIDOR: muestra cómo la app se comunica con la API.
/// Estado de la conexión, los endpoints y cada petición que se hizo.
class ServidorScreen extends StatelessWidget {
  final JuegoController controller;
  const ServidorScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final c = controller;
        final color = c.enLinea ? Tema.turquesa : Tema.rojo;

        return ListView(
          padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 16, 20, 130),
          children: [
            Text('Servidor', style: Tema.display(28, peso: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('Así se conecta la app con la base de datos en la nube.',
                style: TextStyle(color: Tema.suave)),
            const SizedBox(height: 20),

            // ---------- Arquitectura ----------
            Container(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
              decoration: BoxDecoration(
                color: Tema.panel,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Tema.linea),
              ),
              child: const Row(
                children: [
                  _Nodo(icono: Icons.phone_android_rounded, titulo: 'App', detalle: 'Flutter', color: Tema.magenta),
                  _Flecha(texto: 'HTTP'),
                  _Nodo(icono: Icons.dns_rounded, titulo: 'API', detalle: 'Express · Render', color: Color(0xFF6FA8FF)),
                  _Flecha(texto: 'Mongoose'),
                  _Nodo(icono: Icons.storage_rounded, titulo: 'Base de datos', detalle: 'MongoDB Atlas', color: Tema.turquesa),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ---------- Estado ----------
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Tema.panel,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: color.withOpacity(0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: color, blurRadius: 8)],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(c.enLinea ? 'Conectado' : 'Sin conexión', style: Tema.display(16, color: color)),
                      const Spacer(),
                      if (c.latencia != null)
                        Text('${c.latencia} ms', style: Tema.display(16, color: Tema.texto)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SelectableText(ApiConfig.baseUrl, style: const TextStyle(color: Tema.suave)),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: c.probarConexion,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Tema.texto,
                        side: const BorderSide(color: Tema.linea),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.network_check_rounded),
                      label: const Text('Probar conexión', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),

            // ---------- Endpoints ----------
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 24, 4, 12),
              child: Text('Endpoints', style: Tema.display(16)),
            ),
            ...const [
              ['GET', '/api/juegos', 'Lista todos los juegos'],
              ['POST', '/api/juegos', 'Crea un juego'],
              ['PUT', '/api/juegos/:id', 'Actualiza un juego'],
              ['DELETE', '/api/juegos/:id', 'Elimina un juego'],
              ['GET', '/api/health', 'Revisa si el servidor responde'],
            ].map((e) => _FilaEndpoint(metodo: e[0], ruta: e[1], detalle: e[2])),

            // ---------- Actividad ----------
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 24, 4, 12),
              child: Text('Últimas peticiones', style: Tema.display(16)),
            ),
            ValueListenableBuilder<List<Peticion>>(
              valueListenable: JuegoApi.registro,
              builder: (context, lista, _) {
                if (lista.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('Todavía no hay peticiones. Desliza el catálogo hacia abajo para recargar.',
                        style: TextStyle(color: Tema.suave)),
                  );
                }
                return Container(
                  decoration: BoxDecoration(
                    color: Tema.panel,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Tema.linea),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < lista.length; i++) ...[
                        _FilaPeticion(p: lista[i]),
                        if (i < lista.length - 1) const Divider(height: 1, color: Tema.linea),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _Nodo extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String detalle;
  final Color color;
  const _Nodo({required this.icono, required this.titulo, required this.detalle, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(0.5)),
            ),
            child: Icon(icono, color: color),
          ),
          const SizedBox(height: 8),
          Text(titulo, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
          Text(detalle, textAlign: TextAlign.center, style: const TextStyle(color: Tema.suave, fontSize: 11)),
        ],
      ),
    );
  }
}

class _Flecha extends StatelessWidget {
  final String texto;
  const _Flecha({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30),
      child: Column(
        children: [
          Text(texto, style: const TextStyle(color: Tema.suave, fontSize: 9.5)),
          const Icon(Icons.swap_horiz_rounded, color: Tema.suave, size: 20),
        ],
      ),
    );
  }
}

class _Metodo extends StatelessWidget {
  final String metodo;
  const _Metodo(this.metodo);

  @override
  Widget build(BuildContext context) {
    final color = Tema.colorMetodo(metodo);
    return Container(
      width: 64,
      padding: const EdgeInsets.symmetric(vertical: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(metodo, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
    );
  }
}

class _FilaEndpoint extends StatelessWidget {
  final String metodo;
  final String ruta;
  final String detalle;
  const _FilaEndpoint({required this.metodo, required this.ruta, required this.detalle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          _Metodo(metodo),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ruta, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(detalle, style: const TextStyle(color: Tema.suave, fontSize: 12.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaPeticion extends StatelessWidget {
  final Peticion p;
  const _FilaPeticion({required this.p});

  String _hora(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final colorCodigo = p.exitosa ? Tema.turquesa : Tema.rojo;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          _Metodo(p.metodo),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.ruta, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                Text('${_hora(p.hora)}  ·  ${p.milisegundos} ms',
                    style: const TextStyle(color: Tema.suave, fontSize: 12)),
              ],
            ),
          ),
          Text(p.codigo?.toString() ?? 'Error',
              style: TextStyle(color: colorCodigo, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
