const mongoose = require('mongoose');

/**
 * Conecta con MongoDB Atlas usando la cadena de conexión del archivo .env
 */
async function conectarDB() {
  const uri = process.env.MONGODB_URI;
  if (!uri) {
    throw new Error('Falta la variable MONGODB_URI (revisa tu archivo .env o las variables de Render)');
  }
  await mongoose.connect(uri);
  console.log(`✅ Conectado a MongoDB: ${mongoose.connection.name}`);
}

module.exports = conectarDB;
