const { Schema, model } = require('mongoose');

const PLATAFORMAS = ['PC', 'PlayStation', 'Xbox', 'Nintendo', 'Móvil'];
const GENEROS = ['Acción', 'Aventura', 'RPG', 'Deportes', 'Carreras', 'Estrategia', 'Shooter', 'Terror', 'Indie'];

/**
 * MODELO: cómo se guarda un videojuego en la colección "juegos" de MongoDB
 */
const juegoSchema = new Schema(
  {
    titulo: {
      type: String,
      required: [true, 'El título es obligatorio'],
      trim: true,
      maxlength: [80, 'El título no puede pasar de 80 caracteres'],
    },
    plataforma: {
      type: String,
      required: [true, 'La plataforma es obligatoria'],
      enum: { values: PLATAFORMAS, message: 'Plataforma no válida' },
    },
    genero: {
      type: String,
      required: [true, 'El género es obligatorio'],
      enum: { values: GENEROS, message: 'Género no válido' },
    },
    precio: {
      type: Number,
      required: [true, 'El precio es obligatorio'],
      min: [0, 'El precio no puede ser negativo'],
    },
    stock: {
      type: Number,
      default: 0,
      min: [0, 'El stock no puede ser negativo'],
    },
    rating: {
      type: Number,
      default: 0,
      min: 0,
      max: 5,
    },
    lanzamiento: {
      type: Number,
      min: [1970, 'Año no válido'],
      max: [2030, 'Año no válido'],
    },
    descripcion: { type: String, trim: true, default: '' },
    imagenUrl: { type: String, trim: true, default: '' },
    favorito: { type: Boolean, default: false },
  },
  {
    timestamps: true, // agrega createdAt y updatedAt
    toJSON: {
      // Devuelve "id" en vez de "_id" y quita "__v"
      transform: (_doc, ret) => {
        ret.id = ret._id.toString();
        delete ret._id;
        delete ret.__v;
        return ret;
      },
    },
  }
);

module.exports = model('Juego', juegoSchema);
module.exports.PLATAFORMAS = PLATAFORMAS;
module.exports.GENEROS = GENEROS;
