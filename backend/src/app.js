const express = require('express');
const cors = require('cors');
const morgan = require('morgan');
const mongoose = require('mongoose');

const juegoRoutes = require('./routes/juegoRoutes');
const errorHandler = require('./middlewares/errorHandler');

const app = express();

// ---------- Middlewares ----------
app.use(cors()); // permite que la app (u otro origen) consuma la API
app.use(express.json()); // lee el body en formato JSON
app.use(morgan('dev')); // muestra cada petición en la consola

// ---------- Rutas ----------
app.get('/', (_req, res) => {
  res.json({
    api: 'GameVault API',
    version: '1.0.0',
    endpoints: {
      listar: 'GET /api/juegos',
      obtener: 'GET /api/juegos/:id',
      crear: 'POST /api/juegos',
      actualizar: 'PUT /api/juegos/:id',
      eliminar: 'DELETE /api/juegos/:id',
      salud: 'GET /api/health',
    },
  });
});

// Para comprobar que el servidor y la base de datos están vivos
app.get('/api/health', (_req, res) => {
  const conectado = mongoose.connection.readyState === 1;
  res.json({ estado: 'ok', baseDeDatos: conectado ? 'conectada' : 'desconectada', hora: new Date() });
});

app.use('/api/juegos', juegoRoutes);

// Ruta no encontrada
app.use((_req, res) => res.status(404).json({ mensaje: 'Ruta no encontrada' }));

// Errores
app.use(errorHandler);

module.exports = app;
