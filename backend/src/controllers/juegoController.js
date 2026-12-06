const Juego = require('../models/Juego');

/**
 * CONTROLADOR: aquí está la lógica de cada endpoint del CRUD
 */

// GET /api/juegos?q=zelda&plataforma=Nintendo&orden=precio
async function listar(req, res, next) {
  try {
    const { q, plataforma, genero, orden } = req.query;
    const filtro = {};

    if (q) filtro.titulo = { $regex: q, $options: 'i' }; // búsqueda sin importar mayúsculas
    if (plataforma) filtro.plataforma = plataforma;
    if (genero) filtro.genero = genero;

    const ordenes = {
      precio: { precio: 1 },
      rating: { rating: -1 },
      titulo: { titulo: 1 },
    };

    const juegos = await Juego.find(filtro).sort(ordenes[orden] || { createdAt: -1 });
    res.json(juegos);
  } catch (error) {
    next(error);
  }
}

// GET /api/juegos/:id
async function obtener(req, res, next) {
  try {
    const juego = await Juego.findById(req.params.id);
    if (!juego) return res.status(404).json({ mensaje: 'Juego no encontrado' });
    res.json(juego);
  } catch (error) {
    next(error);
  }
}

// POST /api/juegos
async function crear(req, res, next) {
  try {
    const juego = await Juego.create(req.body);
    res.status(201).json(juego);
  } catch (error) {
    next(error);
  }
}

// PUT /api/juegos/:id
async function actualizar(req, res, next) {
  try {
    const juego = await Juego.findByIdAndUpdate(req.params.id, req.body, {
      new: true, // devuelve el documento ya actualizado
      runValidators: true, // vuelve a validar los campos
    });
    if (!juego) return res.status(404).json({ mensaje: 'Juego no encontrado' });
    res.json(juego);
  } catch (error) {
    next(error);
  }
}

// DELETE /api/juegos/:id
async function eliminar(req, res, next) {
  try {
    const juego = await Juego.findByIdAndDelete(req.params.id);
    if (!juego) return res.status(404).json({ mensaje: 'Juego no encontrado' });
    res.json({ mensaje: 'Juego eliminado', id: req.params.id });
  } catch (error) {
    next(error);
  }
}

// GET /api/juegos/meta/opciones -> listas para los formularios
function opciones(_req, res) {
  res.json({ plataformas: Juego.PLATAFORMAS, generos: Juego.GENEROS });
}

module.exports = { listar, obtener, crear, actualizar, eliminar, opciones };
