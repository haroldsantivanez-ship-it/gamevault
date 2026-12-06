import 'package:flutter/material.dart';

import '../controllers/juego_controller.dart';
import '../core/tema.dart';
import '../models/juego.dart';
import '../widgets/portada_juego.dart';
import 'form_screen.dart';

/// DETALLE: muestra un juego; desde aquí se edita (PUT), se cambia el stock (PUT)
/// o se elimina (DELETE)
class DetalleScreen extends StatefulWidget {
  final JuegoController controller;
  final String juegoId;
  final String heroTag;

  const DetalleScreen({
    super.key,
    required this.controller,
    required this.juegoId,
    required this.heroTag,
  });

  @override
  State<DetalleScreen> createState() => _DetalleScreenState();
}

class _DetalleScreenState extends State<DetalleScreen> {
  bool _ocupado = false;
  JuegoController get c => widget.controller;

  void _aviso(String texto) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));

  Future<void> _editar(Juego juego) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FormScreen(controller: c, juego: juego)),
    );
    if (ok == true && mounted) _aviso('Cambios guardados');
  }

  Future<void> _stock(Juego juego, int cambio) async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final e = await c.cambiarStock(juego, cambio); // PUT
    if (!mounted) return;
    setState(() => _ocupado = false);
    if (e != null) _aviso(e);
  }

  Future<void> _eliminar(Juego juego) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Tema.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: const BorderSide(color: Tema.linea),
        ),
        icon: const Icon(Icons.delete_forever_rounded, color: Tema.rojo, size: 40),
        title: Text('¿Eliminar este juego?', style: Tema.display(17)),
        content: Text(
          '"${juego.titulo}" se borrará de la base de datos en la nube.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Tema.suave),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar', style: TextStyle(color: Tema.suave)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Tema.rojo),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
    if (confirmar != true) return;

    setState(() => _ocupado = true);
    final e = await c.eliminar(juego.id!); // DELETE
    if (!mounted) return;
    if (e == null) {
      Navigator.pop(context, true);
    } else {
      setState(() => _ocupado = false);
      _aviso(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final juego = c.porId(widget.juegoId);
        if (juego == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final color = Tema.colorPlataforma(juego.plataforma);
        final ancho = MediaQuery.of(context).size.width * 0.52;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // ---------- Cartucho grande con brillo ----------
              SliverToBoxAdapter(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.1),
                      radius: 0.9,
                      colors: [color.withOpacity(0.35), Tema.noche],
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                              const Spacer(),
                              IconButton(
                                tooltip: 'Favorito',
                                onPressed: () async {
                                  final e = await c.alternarFavorito(juego);
                                  if (e != null) _aviso(e);
                                },
                                icon: Icon(
                                  juego.favorito ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                  color: juego.favorito ? Tema.magenta : Tema.texto,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Transform.rotate(
                          angle: -0.04,
                          child: Container(
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(color: color.withOpacity(0.5), blurRadius: 40, offset: const Offset(0, 18)),
                              ],
                            ),
                            child: Hero(
                              tag: widget.heroTag,
                              child: Cartucho(juego: juego, ancho: ancho),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),

              // ---------- Información ----------
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 130),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Etiqueta(texto: juego.plataforma, icono: Tema.iconoPlataforma(juego.plataforma), color: color),
                          Etiqueta(texto: juego.genero, color: Tema.turquesa),
                          if (juego.lanzamiento != null)
                            Etiqueta(texto: '${juego.lanzamiento}', icono: Icons.event_rounded, color: Tema.suave),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(juego.titulo, style: Tema.display(24, altura: 1.2)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Estrellas(valor: juego.rating, tamano: 20),
                          const Spacer(),
                          Text(juego.precioTexto, style: Tema.display(22, color: Tema.magenta)),
                        ],
                      ),
                      const SizedBox(height: 22),

                      // Stock con botones + y - (cada toque hace un PUT)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Tema.panel,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Tema.linea),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.inventory_2_rounded, color: Tema.turquesa, size: 20),
                                const SizedBox(width: 8),
                                const Text('Stock', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                                const Spacer(),
                                _BotonStock(icono: Icons.remove_rounded, onTap: () => _stock(juego, -1)),
                                SizedBox(
                                  width: 54,
                                  child: Text(
                                    '${juego.stock}',
                                    textAlign: TextAlign.center,
                                    style: Tema.display(18, color: juego.agotado ? Tema.rojo : Tema.texto),
                                  ),
                                ),
                                _BotonStock(icono: Icons.add_rounded, onTap: () => _stock(juego, 1)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: (juego.stock / 30).clamp(0.0, 1.0),
                                minHeight: 7,
                                backgroundColor: Tema.linea,
                                color: juego.agotado ? Tema.rojo : Tema.turquesa,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              juego.agotado ? 'Sin unidades disponibles' : '${juego.stock} unidades disponibles',
                              style: const TextStyle(color: Tema.suave, fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text('Sobre el juego', style: Tema.display(15)),
                      const SizedBox(height: 10),
                      Text(
                        juego.descripcion.isEmpty ? 'Este juego todavía no tiene descripción.' : juego.descripcion,
                        style: const TextStyle(color: Color(0xFFD6D2F0), height: 1.6, fontSize: 15),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Tema.linea),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.cloud_done_rounded, color: Tema.suave, size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Guardado en MongoDB con el id ${juego.id}',
                                style: const TextStyle(color: Tema.suave, fontSize: 12.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: Row(
                children: [
                  SizedBox(
                    width: 58,
                    height: 58,
                    child: OutlinedButton(
                      onPressed: _ocupado ? null : () => _eliminar(juego),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        foregroundColor: Tema.rojo,
                        side: const BorderSide(color: Tema.rojo),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      child: const Icon(Icons.delete_rounded),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 58,
                      child: FilledButton.icon(
                        onPressed: _ocupado ? null : () => _editar(juego),
                        style: FilledButton.styleFrom(
                          backgroundColor: Tema.magenta,
                          foregroundColor: Tema.noche,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                        icon: const Icon(Icons.edit_rounded),
                        label: const Text('Editar juego', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BotonStock extends StatelessWidget {
  final IconData icono;
  final VoidCallback onTap;
  const _BotonStock({required this.icono, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Tema.linea,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(8), child: Icon(icono, size: 20)),
      ),
    );
  }
}
