import 'package:flutter/material.dart';

import '../controllers/juego_controller.dart';
import '../core/tema.dart';
import '../models/juego.dart';
import '../widgets/portada_juego.dart';
import 'detalle_screen.dart';

/// CATÁLOGO (READ): destacados, resumen, filtros y la colección de cartuchos
class HomeScreen extends StatefulWidget {
  final JuegoController controller;
  const HomeScreen({super.key, required this.controller});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _carrusel = PageController(viewportFraction: 0.56);
  bool _enLista = false; // false = grilla, true = lista
  JuegoController get c => widget.controller;

  @override
  void dispose() {
    _carrusel.dispose();
    super.dispose();
  }

  Future<void> _abrir(Juego juego, String heroTag) async {
    final eliminado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DetalleScreen(controller: c, juegoId: juego.id!, heroTag: heroTag),
      ),
    );
    if (eliminado == true && mounted) {
      _avisar('Eliminaste "${juego.titulo}"');
    }
  }

  void _avisar(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final lista = c.filtrados;
        final hayDatos = c.todos.isNotEmpty;

        return RefreshIndicator(
          color: Tema.magenta,
          backgroundColor: Tema.panel,
          onRefresh: c.cargar, // deslizar hacia abajo vuelve a pedir los datos a la API
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _Encabezado(controller: c)),

              if (c.cargando && !hayDatos)
                const SliverToBoxAdapter(child: _Cargando())
              else if (c.error != null && !hayDatos)
                SliverToBoxAdapter(child: _Error(mensaje: c.error!, onReintentar: c.cargar))
              else ...[
                // ---------- Destacados ----------
                if (c.destacados.isNotEmpty) ...[
                  const SliverToBoxAdapter(child: _Titulo('Mejor calificados')),
                  SliverToBoxAdapter(
                    child: _Carrusel(
                      controller: _carrusel,
                      juegos: c.destacados,
                      onTap: (j) => _abrir(j, 'destacado-${j.id}'),
                    ),
                  ),
                ],

                // ---------- Resumen ----------
                SliverToBoxAdapter(child: _Resumen(controller: c)),

                // ---------- Buscador + vista ----------
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            onChanged: c.buscar,
                            decoration: const InputDecoration(
                              hintText: 'Busca por título o género',
                              prefixIcon: Icon(Icons.search_rounded),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _BotonCuadrado(
                          icono: c.soloFavoritos ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          activo: c.soloFavoritos,
                          onTap: c.alternarSoloFavoritos,
                        ),
                        const SizedBox(width: 8),
                        _BotonCuadrado(
                          icono: _enLista ? Icons.grid_view_rounded : Icons.view_agenda_rounded,
                          activo: false,
                          onTap: () => setState(() => _enLista = !_enLista),
                        ),
                      ],
                    ),
                  ),
                ),

                // ---------- Plataformas ----------
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 62,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
                      children: ['Todas', ...Juego.plataformas].map((p) {
                        final activo = c.plataforma == p;
                        final color = Tema.colorPlataforma(p);
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () => c.filtrarPlataforma(p),
                            borderRadius: BorderRadius.circular(22),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                color: activo ? color.withOpacity(0.18) : Colors.transparent,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(color: activo ? color : Tema.linea, width: 1.4),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Tema.iconoPlataforma(p), size: 16, color: color),
                                  const SizedBox(width: 6),
                                  Text(p,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: activo ? Tema.texto : Tema.suave,
                                      )),
                                  const SizedBox(width: 6),
                                  Text('${c.contarPlataforma(p)}',
                                      style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: _Titulo(
                    c.soloFavoritos ? 'Tus favoritos' : 'Colección',
                    extra: '${lista.length} juegos',
                  ),
                ),

                if (lista.isEmpty)
                  const SliverToBoxAdapter(child: _Vacio())
                else if (_enLista)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 130),
                    sliver: SliverList.separated(
                      itemCount: lista.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) => _FilaJuego(
                        juego: lista[i],
                        onTap: () => _abrir(lista[i], 'lista-${lista[i].id}'),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 130),
                    sliver: SliverLayoutBuilder(builder: (context, constraints) {
                      final ancho = (constraints.crossAxisExtent - 16) / 2;
                      return SliverGrid.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 20,
                          mainAxisExtent: ancho * 1.32 + 58,
                        ),
                        itemCount: lista.length,
                        itemBuilder: (context, i) => _CeldaJuego(
                          juego: lista[i],
                          ancho: ancho,
                          onTap: () => _abrir(lista[i], 'grilla-${lista[i].id}'),
                          onFavorito: () async {
                            final e = await c.alternarFavorito(lista[i]);
                            if (e != null) _avisar(e);
                          },
                        ),
                      );
                    }),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

// ======================= Partes de la pantalla =======================

class _Encabezado extends StatelessWidget {
  final JuegoController controller;
  const _Encabezado({required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final color = c.cargando ? Tema.ambar : (c.enLinea ? Tema.turquesa : Tema.rojo);
    final estado = c.cargando ? 'Conectando' : (c.enLinea ? 'API en línea' : 'Sin conexión');

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Hola, equipo', style: TextStyle(color: Tema.suave, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text('GameVault', style: Tema.display(30, peso: FontWeight.w800)),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withOpacity(0.5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: color, blurRadius: 8)],
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(estado, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  final String texto;
  final String? extra;
  const _Titulo(this.texto, {this.extra});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(texto, style: Tema.display(17)),
          const Spacer(),
          if (extra != null)
            Text(extra!, style: const TextStyle(color: Tema.suave, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Carrusel de destacados: los cartuchos de los lados se inclinan y se achican
class _Carrusel extends StatefulWidget {
  final PageController controller;
  final List<Juego> juegos;
  final ValueChanged<Juego> onTap;
  const _Carrusel({required this.controller, required this.juegos, required this.onTap});

  @override
  State<_Carrusel> createState() => _CarruselState();
}

class _CarruselState extends State<_Carrusel> {
  int _actual = 0;

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.of(context).size.width * 0.5;
    final juego = widget.juegos[_actual.clamp(0, widget.juegos.length - 1)];

    return Column(
      children: [
        SizedBox(
          height: ancho * 1.32 + 30,
          child: PageView.builder(
            controller: widget.controller,
            itemCount: widget.juegos.length,
            onPageChanged: (i) => setState(() => _actual = i),
            itemBuilder: (context, i) {
              final j = widget.juegos[i];
              return AnimatedBuilder(
                animation: widget.controller,
                builder: (context, child) {
                  double pagina = _actual.toDouble();
                  if (widget.controller.hasClients && widget.controller.position.haveDimensions) {
                    pagina = widget.controller.page ?? pagina;
                  }
                  final d = (i - pagina).clamp(-1.0, 1.0);
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0012) // perspectiva
                      ..translate(0.0, d.abs() * 22)
                      ..rotateY(-d * 0.45)
                      ..scale(1 - d.abs() * 0.12),
                    child: Opacity(opacity: 1 - d.abs() * 0.35, child: child),
                  );
                },
                child: Center(
                  child: GestureDetector(
                    onTap: () => widget.onTap(j),
                    child: Container(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Tema.colorPlataforma(j.plataforma).withOpacity(0.45),
                            blurRadius: 30,
                            offset: const Offset(0, 14),
                          ),
                        ],
                      ),
                      child: Hero(
                        tag: 'destacado-${j.id}',
                        child: Cartucho(juego: j, ancho: ancho),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Column(
            key: ValueKey(juego.id),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Estrellas(valor: juego.rating, tamano: 16),
                  const SizedBox(width: 10),
                  Text(juego.precioTexto,
                      style: const TextStyle(color: Tema.magenta, fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.juegos.length, (i) {
                  final activo = i == _actual;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: activo ? 20 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: activo ? Tema.magenta : Tema.linea,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Resumen del catálogo en una franja con divisiones
class _Resumen extends StatelessWidget {
  final JuegoController controller;
  const _Resumen({required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    Widget dato(String valor, String etiqueta, Color color) => Expanded(
          child: Column(
            children: [
              Text(valor, style: Tema.display(22, color: color)),
              const SizedBox(height: 2),
              Text(etiqueta, style: const TextStyle(color: Tema.suave, fontSize: 12.5)),
            ],
          ),
        );
    Widget division() => Container(width: 1, height: 36, color: Tema.linea);

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 22, 20, 0),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Tema.linea),
      ),
      child: Row(
        children: [
          dato('${c.todos.length}', 'juegos', Tema.texto),
          division(),
          dato('${c.totalStock}', 'en stock', Tema.turquesa),
          division(),
          dato(c.ratingPromedio.toStringAsFixed(1), 'rating', Tema.ambar),
          division(),
          dato('${c.favoritos}', 'favoritos', Tema.magenta),
        ],
      ),
    );
  }
}

class _BotonCuadrado extends StatelessWidget {
  final IconData icono;
  final bool activo;
  final VoidCallback onTap;
  const _BotonCuadrado({required this.icono, required this.activo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: activo ? Tema.magenta.withOpacity(0.18) : Tema.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: activo ? Tema.magenta : Tema.linea),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 54,
          height: 54,
          child: Icon(icono, color: activo ? Tema.magenta : Tema.suave),
        ),
      ),
    );
  }
}

/// Celda de la grilla: cartucho + datos debajo
class _CeldaJuego extends StatelessWidget {
  final Juego juego;
  final double ancho;
  final VoidCallback onTap;
  final VoidCallback onFavorito;

  const _CeldaJuego({required this.juego, required this.ancho, required this.onTap, required this.onFavorito});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Hero(tag: 'grilla-${juego.id}', child: Cartucho(juego: juego, ancho: ancho)),
              if (juego.agotado)
                Positioned(
                  left: ancho * 0.1,
                  top: ancho * 0.2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: Tema.rojo, borderRadius: BorderRadius.circular(6)),
                    child: const Text('Agotado',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(juego.precioTexto,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(
                      juego.genero,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Tema.colorPlataforma(juego.plataforma),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onFavorito,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    juego.favorito ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: juego.favorito ? Tema.magenta : Tema.suave,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Fila de la vista en lista
class _FilaJuego extends StatelessWidget {
  final Juego juego;
  final VoidCallback onTap;
  const _FilaJuego({required this.juego, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = Tema.colorPlataforma(juego.plataforma);
    return Material(
      color: Tema.panel,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Hero(
                tag: 'lista-${juego.id}',
                child: Cartucho(juego: juego, ancho: 66, mostrarTitulo: false),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(juego.titulo,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5, height: 1.2)),
                    const SizedBox(height: 4),
                    Row(children: [
                      Icon(Tema.iconoPlataforma(juego.plataforma), size: 14, color: color),
                      const SizedBox(width: 4),
                      Text(juego.plataforma,
                          style: TextStyle(color: color, fontSize: 12.5, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 8),
                      Estrellas(valor: juego.rating, tamano: 13),
                    ]),
                    const SizedBox(height: 8),
                    // barra de stock
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: (juego.stock / 30).clamp(0.0, 1.0),
                        minHeight: 5,
                        backgroundColor: Tema.linea,
                        color: juego.agotado ? Tema.rojo : Tema.turquesa,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(juego.agotado ? 'Agotado' : '${juego.stock} en stock',
                        style: const TextStyle(color: Tema.suave, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(juego.precioTexto, style: Tema.display(13, color: Tema.magenta)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cargando extends StatelessWidget {
  const _Cargando();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(40, 80, 40, 40),
      child: Column(
        children: [
          CircularProgressIndicator(color: Tema.magenta),
          SizedBox(height: 18),
          Text('Conectando con la API', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          SizedBox(height: 6),
          Text(
            'Si el servidor estaba en reposo, la primera carga tarda hasta un minuto.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Tema.suave),
          ),
        ],
      ),
    );
  }
}

class _Error extends StatelessWidget {
  final String mensaje;
  final VoidCallback onReintentar;
  const _Error({required this.mensaje, required this.onReintentar});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 70, 40, 40),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded, size: 64, color: Tema.rojo),
          const SizedBox(height: 14),
          Text('No se pudo cargar el catálogo', textAlign: TextAlign.center, style: Tema.display(16)),
          const SizedBox(height: 8),
          Text(mensaje, textAlign: TextAlign.center, style: const TextStyle(color: Tema.suave)),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onReintentar,
            style: FilledButton.styleFrom(backgroundColor: Tema.magenta, foregroundColor: Tema.noche),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Reintentar', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _Vacio extends StatelessWidget {
  const _Vacio();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(40, 30, 40, 140),
      child: Column(
        children: [
          Icon(Icons.videogame_asset_off_rounded, size: 56, color: Tema.suave),
          SizedBox(height: 12),
          Text('No hay juegos con ese filtro', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          SizedBox(height: 4),
          Text('Cambia la plataforma o toca + para agregar uno.',
              textAlign: TextAlign.center, style: TextStyle(color: Tema.suave)),
        ],
      ),
    );
  }
}
