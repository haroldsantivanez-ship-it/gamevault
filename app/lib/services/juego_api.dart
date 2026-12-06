import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/juego.dart';

/// Error con un mensaje entendible para mostrar en la app
class ApiException implements Exception {
  final String mensaje;
  ApiException(this.mensaje);
  @override
  String toString() => mensaje;
}

/// Registro de una petición HTTP (se muestra en la pantalla "Servidor")
class Peticion {
  final String metodo;
  final String ruta;
  final int? codigo; // null si no hubo respuesta
  final int milisegundos;
  final DateTime hora;

  Peticion(this.metodo, this.ruta, this.codigo, this.milisegundos) : hora = DateTime.now();

  bool get exitosa => codigo != null && codigo! >= 200 && codigo! < 300;
}

/// SERVICIO: la única parte de la app que habla con la API.
/// Cada método hace una petición HTTP y devuelve objetos Juego.
class JuegoApi {
  final http.Client _client;
  JuegoApi({http.Client? client}) : _client = client ?? http.Client();

  /// Historial de peticiones (las últimas 30)
  static final ValueNotifier<List<Peticion>> registro = ValueNotifier([]);

  static const _headers = {'Content-Type': 'application/json'};

  /// READ -> GET /api/juegos
  Future<List<Juego>> listar() async {
    final res = await _enviar('GET', ApiConfig.juegos, () => _client.get(Uri.parse(ApiConfig.juegos)));
    final List<dynamic> datos = jsonDecode(res.body);
    return datos.map((j) => Juego.fromJson(j as Map<String, dynamic>)).toList();
  }

  /// CREATE -> POST /api/juegos
  Future<Juego> crear(Juego juego) async {
    final res = await _enviar('POST', ApiConfig.juegos, () => _client.post(
          Uri.parse(ApiConfig.juegos),
          headers: _headers,
          body: jsonEncode(juego.toJson()),
        ));
    return Juego.fromJson(jsonDecode(res.body));
  }

  /// UPDATE -> PUT /api/juegos/:id
  Future<Juego> actualizar(Juego juego) async {
    final url = '${ApiConfig.juegos}/${juego.id}';
    final res = await _enviar('PUT', url, () => _client.put(
          Uri.parse(url),
          headers: _headers,
          body: jsonEncode(juego.toJson()),
        ));
    return Juego.fromJson(jsonDecode(res.body));
  }

  /// DELETE -> DELETE /api/juegos/:id
  Future<void> eliminar(String id) async {
    final url = '${ApiConfig.juegos}/$id';
    await _enviar('DELETE', url, () => _client.delete(Uri.parse(url)));
  }

  /// Prueba la conexión: devuelve los milisegundos que tardó, o null si falló
  Future<int?> ping() async {
    try {
      final res = await _enviar('GET', ApiConfig.health, () => _client.get(Uri.parse(ApiConfig.health)));
      return res.statusCode == 200 ? registro.value.first.milisegundos : null;
    } catch (_) {
      return null;
    }
  }

  /// Hace la petición, mide el tiempo, la guarda en el registro y traduce los errores
  Future<http.Response> _enviar(
    String metodo,
    String url,
    Future<http.Response> Function() peticion,
  ) async {
    final ruta = url.replaceFirst(ApiConfig.baseUrl, '');
    final reloj = Stopwatch()..start();
    try {
      final res = await peticion().timeout(ApiConfig.timeout);
      _anotar(Peticion(metodo, ruta, res.statusCode, reloj.elapsedMilliseconds));
      if (res.statusCode >= 200 && res.statusCode < 300) return res;

      // La API responde { mensaje, errores } cuando algo sale mal
      String mensaje = 'Error ${res.statusCode}';
      try {
        final cuerpo = jsonDecode(res.body);
        mensaje = cuerpo['mensaje'] ?? mensaje;
        if (cuerpo['errores'] is List) mensaje += ': ${(cuerpo['errores'] as List).join(', ')}';
      } catch (_) {}
      throw ApiException(mensaje);
    } on SocketException {
      _anotar(Peticion(metodo, ruta, null, reloj.elapsedMilliseconds));
      throw ApiException('Sin conexión. Revisa tu internet.');
    } on TimeoutException {
      _anotar(Peticion(metodo, ruta, null, reloj.elapsedMilliseconds));
      throw ApiException('La API tardó demasiado en responder. Intenta otra vez.');
    } on http.ClientException {
      _anotar(Peticion(metodo, ruta, null, reloj.elapsedMilliseconds));
      throw ApiException('No se pudo conectar con la API.');
    }
  }

  void _anotar(Peticion p) {
    registro.value = [p, ...registro.value].take(30).toList();
  }
}
