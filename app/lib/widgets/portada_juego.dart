import 'package:flutter/material.dart';

import '../core/tema.dart';
import '../models/juego.dart';

/// Arte del juego: imagen (si tiene imagenUrl) o un degradado de su plataforma
/// con círculos y el ícono de la consola.
class ArteJuego extends StatelessWidget {
  final Juego juego;
  const ArteJuego({super.key, required this.juego});

  @override
  Widget build(BuildContext context) {
    final colores = Tema.coloresPlataforma(juego.plataforma);
    final icono = Tema.iconoPlataforma(juego.plataforma);

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colores,
            ),
          ),
          child: LayoutBuilder(builder: (context, c) {
            final w = c.maxWidth;
            return Stack(
              fit: StackFit.expand,
              children: [
                // anillos concéntricos
                for (var i = 0; i < 4; i++)
                  Positioned(
                    right: -w * (0.35 + i * 0.18),
                    top: -w * (0.35 + i * 0.18),
                    child: Container(
                      width: w * (0.9 + i * 0.36),
                      height: w * (0.9 + i * 0.36),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withOpacity(0.10 - i * 0.02), width: 1.4),
                      ),
                    ),
                  ),
                Positioned(
                  right: w * 0.08,
                  top: w * 0.1,
                  child: Icon(icono, size: w * 0.34, color: Colors.white.withOpacity(0.85)),
                ),
              ],
            );
          }),
        ),
        if (juego.imagenUrl.isNotEmpty)
          Image.network(
            juego.imagenUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            loadingBuilder: (context, child, progreso) =>
                progreso == null ? child : const SizedBox.shrink(),
          ),
      ],
    );
  }
}

/// Forma del cartucho: rectángulo redondeado con la esquina superior derecha cortada
class _FormaCartucho extends CustomClipper<Path> {
  @override
  Path getClip(Size s) {
    final r = s.width * 0.07;
    final corte = s.width * 0.17;
    return Path()
      ..moveTo(r, 0)
      ..lineTo(s.width - corte, 0)
      ..lineTo(s.width, corte)
      ..lineTo(s.width, s.height - r)
      ..quadraticBezierTo(s.width, s.height, s.width - r, s.height)
      ..lineTo(r, s.height)
      ..quadraticBezierTo(0, s.height, 0, s.height - r)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// CARTUCHO: la "card" de cada juego, con forma de cartucho de consola.
/// Arriba tiene las ranuras, en medio la etiqueta con el arte y el título,
/// y abajo los contactos dorados.
class Cartucho extends StatelessWidget {
  final Juego juego;
  final double ancho;
  final bool mostrarTitulo;

  const Cartucho({
    super.key,
    required this.juego,
    required this.ancho,
    this.mostrarTitulo = true,
  });

  double get alto => ancho * 1.32;

  @override
  Widget build(BuildContext context) {
    final w = ancho;
    final color = Tema.colorPlataforma(juego.plataforma);
    final carcasa = Color.lerp(color, Tema.noche, 0.62)!;

    return SizedBox(
      width: w,
      height: alto,
      child: ClipPath(
        clipper: _FormaCartucho(),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color.lerp(carcasa, Colors.white, 0.08)!, carcasa],
            ),
          ),
          padding: EdgeInsets.fromLTRB(w * 0.07, w * 0.13, w * 0.07, w * 0.06),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // ranuras de agarre
              Positioned(
                top: -w * 0.085,
                left: 0,
                child: Row(
                  children: List.generate(
                    5,
                    (_) => Container(
                      width: w * 0.07,
                      height: 2.5,
                      margin: EdgeInsets.only(right: w * 0.025),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.22),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
              Column(
                children: [
                  // etiqueta
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(w * 0.05),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ArteJuego(juego: juego),
                          if (mostrarTitulo) ...[
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  stops: [0.35, 1],
                                  colors: [Colors.transparent, Color(0xD9000000)],
                                ),
                              ),
                            ),
                            Positioned(
                              left: w * 0.06,
                              right: w * 0.06,
                              bottom: w * 0.06,
                              child: Text(
                                juego.titulo,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: Tema.display(w * 0.085, altura: 1.12),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: w * 0.05),
                  // contactos
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      9,
                      (_) => Container(
                        width: w * 0.055,
                        height: w * 0.045,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0B354).withOpacity(0.75),
                          borderRadius: BorderRadius.circular(1.5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Estrellas de calificación (solo lectura)
class Estrellas extends StatelessWidget {
  final int valor;
  final double tamano;
  const Estrellas({super.key, required this.valor, this.tamano = 14});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (i) => Icon(
          i < valor ? Icons.star_rounded : Icons.star_outline_rounded,
          size: tamano,
          color: i < valor ? Tema.ambar : Tema.linea,
        ),
      ),
    );
  }
}

/// Etiqueta pequeña con ícono
class Etiqueta extends StatelessWidget {
  final String texto;
  final IconData? icono;
  final Color color;
  const Etiqueta({super.key, required this.texto, this.icono, this.color = Tema.magenta});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icono != null) ...[
            Icon(icono, size: 13, color: color),
            const SizedBox(width: 5),
          ],
          Text(texto, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
