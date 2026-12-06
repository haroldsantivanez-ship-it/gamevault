import 'package:flutter/foundation.dart';

import '../models/juego.dart';
import '../services/juego_api.dart';

/// CONTROLADOR: guarda la lista en memoria, maneja los estados
/// (cargando / error / listo), los filtros y llama al servicio de la API.
class JuegoController extends ChangeNotifier {
  final JuegoApi _api;
  JuegoController({JuegoApi? api}) : _api = api ?? JuegoApi();

  List<Juego> _juegos = [];
  bool cargando = false;
  String? error;
  bool enLinea = false;
  int? latencia; // ms del último ping

  String busqueda = '';
  String plataforma = 'Todas';
  bool soloFavoritos = false;

  // ---------- Lectura ----------
  List<Juego> get todos => _juegos;

  List<Juego> get filtrados {
    final q = busqueda.toLowerCase().trim();
    return _juegos.where((j) {
      final okPlataforma = plataforma == 'Todas' || j.plataforma == plataforma;
      final okFavorito = !soloFavoritos || j.favorito;
      final okTexto = q.isEmpty ||
          j.titulo.toLowerCase().contains(q) ||
          j.genero.toLowerCase().contains(q);
      return okPlataforma && okFavorito && okTexto;
    }).toList();
  }

  /// Los mejor calificados, para el carrusel de destacados
  List<Juego> get destacados {
    final lista = [..._juegos]..sort((a, b) => b.rating.compareTo(a.rating));
    return lista.take(5).toList();
  }

  Juego? porId(String id) => _juegos.where((j) => j.id == id).firstOrNull;

  int get totalStock => _juegos.fold(0, (s, j) => s + j.stock);
  double get ratingPromedio =>
      _juegos.isEmpty ? 0 : _juegos.fold(0, (s, j) => s + j.rating) / _juegos.length;
  int get favoritos => _juegos.where((j) => j.favorito).length;
  int contarPlataforma(String p) =>
      p == 'Todas' ? _juegos.length : _juegos.where((j) => j.plataforma == p).length;

  // ---------- Acciones ----------
  Future<void> cargar() async {
    cargando = true;
    error = null;
    notifyListeners();
    try {
      _juegos = await _api.listar(); // GET
      enLinea = true;
    } on ApiException catch (e) {
      error = e.mensaje;
      enLinea = false;
    }
    cargando = false;
    notifyListeners();
  }

  Future<void> probarConexion() async {
    latencia = await _api.ping();
    enLinea = latencia != null;
    notifyListeners();
  }

  /// Cada acción devuelve null si salió bien, o el mensaje de error
  Future<String?> crear(Juego juego) => _ejecutar(() async {
        final nuevo = await _api.crear(juego); // POST
        _juegos = [nuevo, ..._juegos];
      });

  Future<String?> actualizar(Juego juego) => _ejecutar(() async {
        final actualizado = await _api.actualizar(juego); // PUT
        _juegos = _juegos.map((j) => j.id == actualizado.id ? actualizado : j).toList();
      });

  Future<String?> eliminar(String id) => _ejecutar(() async {
        await _api.eliminar(id); // DELETE
        _juegos = _juegos.where((j) => j.id != id).toList();
      });

  Future<String?> alternarFavorito(Juego juego) =>
      actualizar(juego.copyWith(favorito: !juego.favorito));

  Future<String?> cambiarStock(Juego juego, int cambio) {
    final nuevo = (juego.stock + cambio).clamp(0, 999).toInt();
    return actualizar(juego.copyWith(stock: nuevo));
  }

  void buscar(String texto) {
    busqueda = texto;
    notifyListeners();
  }

  void filtrarPlataforma(String p) {
    plataforma = p;
    notifyListeners();
  }

  void alternarSoloFavoritos() {
    soloFavoritos = !soloFavoritos;
    notifyListeners();
  }

  Future<String?> _ejecutar(Future<void> Function() accion) async {
    try {
      await accion();
      enLinea = true;
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.mensaje;
    }
  }
}
