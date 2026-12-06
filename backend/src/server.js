require('dotenv').config();

const app = require('./app');
const conectarDB = require('./config/db');

const PORT = process.env.PORT || 3000;

// Primero conecta a la base de datos y luego levanta el servidor
conectarDB()
  .then(() => {
    app.listen(PORT, () => console.log(`🚀 API escuchando en el puerto ${PORT}`));
  })
  .catch((error) => {
    console.error('❌ No se pudo conectar a MongoDB:', error.message);
    process.exit(1);
  });
