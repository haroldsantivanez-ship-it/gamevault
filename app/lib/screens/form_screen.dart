import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/juego_controller.dart';
import '../core/tema.dart';
import '../models/juego.dart';
import '../widgets/portada_juego.dart';

/// FORMULARIO: sirve para crear (POST) y para editar (PUT).
/// Arriba se ve el cartucho en vivo mientras se llenan los datos.
class FormScreen extends StatefulWidget {
  final JuegoController controller;
  final Juego? juego; // si llega un juego, se edita

  const FormScreen({super.key, required this.controller, this.juego});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _titulo;
  late final TextEditingController _precio;
  late final TextEditingController _stock;
  late final TextEditingController _anio;
  late final TextEditingController _imagen;
  late final TextEditingController _descripcion;
  late String _plataforma;
  late String _genero;
  late int _rating;
  bool _guardando = false;

  bool get _editando => widget.juego != null;

  @override
  void initState() {
    super.initState();
    final j = widget.juego;
    _titulo = TextEditingController(text: j?.titulo ?? '');
    _precio = TextEditingController(text: j != null ? j.precio.toStringAsFixed(2) : '');
    _stock = TextEditingController(text: j != null ? '${j.stock}' : '');
    _anio = TextEditingController(text: j?.lanzamiento?.toString() ?? '');
    _imagen = TextEditingController(text: j?.imagenUrl ?? '');
    _descripcion = TextEditingController(text: j?.descripcion ?? '');
    _plataforma = j?.plataforma ?? Juego.plataformas.first;
    _genero = j?.genero ?? Juego.generos.first;
    _rating = j?.rating ?? 0;
    // la vista previa se actualiza mientras escribo
    _titulo.addListener(() => setState(() {}));
    _imagen.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final c in [_titulo, _precio, _stock, _anio, _imagen, _descripcion]) {
      c.dispose();
    }
    super.dispose();
  }

  Juego _armar() => Juego(
        id: widget.juego?.id,
        titulo: _titulo.text.trim(),
        plataforma: _plataforma,
        genero: _genero,
        precio: double.parse(_precio.text.replaceAll(',', '.')),
        stock: int.tryParse(_stock.text) ?? 0,
        rating: _rating,
        lanzamiento: int.tryParse(_anio.text),
        descripcion: _descripcion.text.trim(),
        imagenUrl: _imagen.text.trim(),
        favorito: widget.juego?.favorito ?? false,
      );

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _guardando = true);

    final juego = _armar();
    final error = _editando
        ? await widget.controller.actualizar(juego) // PUT
        : await widget.controller.crear(juego); // POST

    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
    } else {
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  // ---------- Validaciones ----------
  String? _requerido(String? v) => (v == null || v.trim().isEmpty) ? 'Escribe el título del juego' : null;

  String? _validarPrecio(String? v) {
    final n = double.tryParse((v ?? '').replaceAll(',', '.'));
    if (n == null) return 'Escribe un precio (0 si es gratis)';
    if (n < 0) return 'El precio no puede ser negativo';
    return null;
  }

  String? _validarAnio(String? v) {
    if (v == null || v.isEmpty) return null; // es opcional
    final n = int.tryParse(v);
    if (n == null || n < 1970 || n > 2030) return 'Usa un año entre 1970 y 2030';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final vista = Juego(
      titulo: _titulo.text.isEmpty ? 'Tu juego' : _titulo.text,
      plataforma: _plataforma,
      genero: _genero,
      precio: 0,
      imagenUrl: _imagen.text.trim(),
    );
    final color = Tema.colorPlataforma(_plataforma);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(context)),
        title: Text(_editando ? 'Editar juego' : 'Nuevo juego'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
          children: [
            // Vista previa del cartucho
            AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              padding: const EdgeInsets.symmetric(vertical: 22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: RadialGradient(
                  radius: 0.9,
                  colors: [color.withOpacity(0.3), Tema.noche],
                ),
                border: Border.all(color: Tema.linea),
              ),
              child: Center(
                child: Transform.rotate(
                  angle: -0.04,
                  child: Cartucho(juego: vista, ancho: 132),
                ),
              ),
            ),
            const SizedBox(height: 18),

            _Seccion(titulo: 'Plataforma', children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: Juego.plataformas.map((p) {
                  final activo = _plataforma == p;
                  final cp = Tema.colorPlataforma(p);
                  return InkWell(
                    onTap: () => setState(() => _plataforma = p),
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: activo ? cp.withOpacity(0.2) : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: activo ? cp : Tema.linea, width: 1.4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Tema.iconoPlataforma(p), size: 16, color: cp),
                          const SizedBox(width: 6),
                          Text(p,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: activo ? Tema.texto : Tema.suave,
                              )),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ]),

            _Seccion(titulo: 'Datos del juego', children: [
              TextFormField(
                controller: _titulo,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Título', prefixIcon: Icon(Icons.title_rounded)),
                validator: _requerido,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _anio,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Año de lanzamiento (opcional)',
                  prefixIcon: Icon(Icons.event_rounded),
                ),
                validator: _validarAnio,
              ),
              const SizedBox(height: 14),
              const Text('Género', style: TextStyle(color: Tema.suave, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: Juego.generos.map((g) {
                  final activo = _genero == g;
                  return ChoiceChip(
                    label: Text(g),
                    selected: activo,
                    onSelected: (_) => setState(() => _genero = g),
                    showCheckmark: false,
                    selectedColor: Tema.turquesa,
                    backgroundColor: Tema.panel,
                    side: BorderSide(color: activo ? Tema.turquesa : Tema.linea),
                    labelStyle: TextStyle(
                      color: activo ? Tema.noche : Tema.suave,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  );
                }).toList(),
              ),
            ]),

            _Seccion(titulo: 'Precio, stock y calificación', children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _precio,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Precio (S/)', prefixIcon: Icon(Icons.sell_rounded)),
                      validator: _validarPrecio,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _stock,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(labelText: 'Stock', prefixIcon: Icon(Icons.inventory_2_rounded)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  return GestureDetector(
                    onTap: () => setState(() => _rating = _rating == i + 1 ? 0 : i + 1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        i < _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: i < _rating ? Tema.ambar : Tema.linea,
                        size: 40,
                      ),
                    ),
                  );
                }),
              ),
            ]),

            _Seccion(titulo: 'Portada y descripción', children: [
              TextFormField(
                controller: _imagen,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Link de la imagen (opcional)',
                  prefixIcon: Icon(Icons.image_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descripcion,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
            ]),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: SizedBox(
            height: 58,
            child: FilledButton.icon(
              onPressed: _guardando ? null : _guardar,
              style: FilledButton.styleFrom(
                backgroundColor: Tema.magenta,
                foregroundColor: Tema.noche,
                disabledBackgroundColor: Tema.magenta.withOpacity(0.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              icon: _guardando
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Tema.noche))
                  : const Icon(Icons.cloud_upload_rounded),
              label: Text(
                _guardando ? 'Guardando...' : (_editando ? 'Guardar cambios' : 'Agregar al catálogo'),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Seccion extends StatelessWidget {
  final String titulo;
  final List<Widget> children;
  const _Seccion({required this.titulo, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Tema.panel,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Tema.linea),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: Tema.display(14)),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}
