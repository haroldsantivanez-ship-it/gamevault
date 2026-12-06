/**
 * Llena la base de datos con juegos de ejemplo.
 * Uso: npm run seed
 */
require('dotenv').config();
const mongoose = require('mongoose');
const conectarDB = require('./config/db');
const Juego = require('./models/Juego');

const juegos = [
  { titulo: 'The Legend of Zelda: Tears of the Kingdom', plataforma: 'Nintendo', genero: 'Aventura', precio: 249.9, stock: 12, rating: 5, lanzamiento: 2023, descripcion: 'Link vuelve a Hyrule con nuevas habilidades para construir y explorar el cielo.' },
  { titulo: 'God of War Ragnarök', plataforma: 'PlayStation', genero: 'Acción', precio: 219.9, stock: 8, rating: 5, lanzamiento: 2022, descripcion: 'Kratos y Atreus viajan por los nueve reinos antes del fin del mundo.' },
  { titulo: 'Forza Horizon 5', plataforma: 'Xbox', genero: 'Carreras', precio: 179.9, stock: 15, rating: 4, lanzamiento: 2021, descripcion: 'Carreras de mundo abierto por los paisajes de México.' },
  { titulo: 'Elden Ring', plataforma: 'PC', genero: 'RPG', precio: 199.9, stock: 6, rating: 5, lanzamiento: 2022, descripcion: 'Un RPG de mundo abierto difícil y lleno de secretos.' },
  { titulo: 'EA Sports FC 25', plataforma: 'PlayStation', genero: 'Deportes', precio: 229.9, stock: 20, rating: 3, lanzamiento: 2024, descripcion: 'El simulador de fútbol con ligas y clubes oficiales.' },
  { titulo: 'Hollow Knight', plataforma: 'PC', genero: 'Indie', precio: 54.9, stock: 30, rating: 5, lanzamiento: 2017, descripcion: 'Metroidvania en un reino de insectos en ruinas.' },
  { titulo: 'Resident Evil 4', plataforma: 'PlayStation', genero: 'Terror', precio: 159.9, stock: 0, rating: 4, lanzamiento: 2023, descripcion: 'Remake del clásico: Leon rescata a la hija del presidente.' },
  { titulo: 'Clash Royale', plataforma: 'Móvil', genero: 'Estrategia', precio: 0, stock: 99, rating: 4, lanzamiento: 2016, descripcion: 'Batallas en tiempo real con cartas y torres.' },
];

(async () => {
  try {
    await conectarDB();
    await Juego.deleteMany({});
    await Juego.insertMany(juegos);
    console.log(`🎮 Se insertaron ${juegos.length} juegos de ejemplo`);
  } catch (error) {
    console.error('❌ Error en el seed:', error.message);
  } finally {
    await mongoose.disconnect();
  }
})();
