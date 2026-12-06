/// MODELO: representa un videojuego tal como viene de la API (JSON)
class Juego {
  final String? id; // lo genera MongoDB; es null cuando todavía no se crea
  final String titulo;
  final String plataforma;
  final String genero;
  final double precio;
  final int stock;
  final int rating; // 0 a 5
  final int? lanzamiento;
  final String descripcion;
  final String imagenUrl;
  final bool favorito;
  final DateTime? creado;

  static const plataformas = ['PC', 'PlayStation', 'Xbox', 'Nintendo', 'Móvil'];
  static const generos = [
    'Acción', 'Aventura', 'RPG', 'Deportes', 'Carreras',
    'Estrategia', 'Shooter', 'Terror', 'Indie',
  ];

  const Juego({
    this.id,
    required this.titulo,
    required this.plataforma,
    required this.genero,
    required this.precio,
    this.stock = 0,
    this.rating = 0,
    this.lanzamiento,
    this.descripcion = '',
    this.imagenUrl = '',
    this.favorito = false,
    this.creado,
  });

  /// JSON (lo que manda la API) -> objeto Dart
  factory Juego.fromJson(Map<String, dynamic> json) {
    return Juego(
      id: json['id'] as String?,
      titulo: json['titulo'] as String,
      plataforma: json['plataforma'] as String,
      genero: json['genero'] as String,
      precio: (json['precio'] as num).toDouble(),
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.round() ?? 0,
      lanzamiento: (json['lanzamiento'] as num?)?.toInt(),
      descripcion: (json['descripcion'] as String?) ?? '',
      imagenUrl: (json['imagenUrl'] as String?) ?? '',
      favorito: (json['favorito'] as bool?) ?? false,
      creado: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
    );
  }

  /// Objeto Dart -> JSON (lo que mandamos en POST y PUT)
  Map<String, dynamic> toJson() {
    return {
      'titulo': titulo,
      'plataforma': plataforma,
      'genero': genero,
      'precio': precio,
      'stock': stock,
      'rating': rating,
      if (lanzamiento != null) 'lanzamiento': lanzamiento,
      'descripcion': descripcion,
      'imagenUrl': imagenUrl,
      'favorito': favorito,
    };
  }

  Juego copyWith({bool? favorito, int? stock, int? rating}) {
    return Juego(
      id: id,
      titulo: titulo,
      plataforma: plataforma,
      genero: genero,
      precio: precio,
      stock: stock ?? this.stock,
      rating: rating ?? this.rating,
      lanzamiento: lanzamiento,
      descripcion: descripcion,
      imagenUrl: imagenUrl,
      favorito: favorito ?? this.favorito,
      creado: creado,
    );
  }

  bool get gratis => precio == 0;
  bool get agotado => stock == 0;
  String get precioTexto => gratis ? 'Gratis' : 'S/ ${precio.toStringAsFixed(2)}';
}
