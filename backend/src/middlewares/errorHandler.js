/**
 * Manejo de errores centralizado: convierte los errores en respuestas JSON claras
 */
function errorHandler(err, _req, res, _next) {
  // id con formato inválido (no es un ObjectId de Mongo)
  if (err.name === 'CastError') {
    return res.status(400).json({ mensaje: 'El id no es válido' });
  }

  // datos que no cumplen las reglas del modelo
  if (err.name === 'ValidationError') {
    const errores = Object.values(err.errors).map((e) => e.message);
    return res.status(400).json({ mensaje: 'Datos inválidos', errores });
  }

  console.error('❌', err);
  res.status(500).json({ mensaje: 'Error interno del servidor' });
}

module.exports = errorHandler;
