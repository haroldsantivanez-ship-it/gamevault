# 🎮 GameVault — CRUD con API en Flutter

Laboratorio de **Aplicaciones Móviles Multiplataforma** (TECSUP)
Integrantes: **Harold Eduardo Santibáñez García** y **Diego**

App Flutter que hace un CRUD de videojuegos consumiendo **nuestra propia API REST**,
hecha con Node.js + Express, con la base de datos en **MongoDB Atlas** (nube)
y publicada en **Render**.

```
📱 App Flutter  ──HTTP (JSON)──▶  🌐 API Express (Render)  ──▶  🍃 MongoDB Atlas
```

## Estructura del repositorio
| Carpeta | Qué tiene |
|---|---|
| `backend/` | API REST (Node.js + Express + Mongoose) |
| `app/` | App móvil en Flutter |

## Endpoints de la API
| Método | Ruta | Acción |
|---|---|---|
| GET | `/api/juegos` | Listar (acepta `?q=`, `?plataforma=`, `?genero=`, `?orden=`) |
| GET | `/api/juegos/:id` | Obtener uno |
| POST | `/api/juegos` | Crear |
| PUT | `/api/juegos/:id` | Actualizar |
| DELETE | `/api/juegos/:id` | Eliminar |
| GET | `/api/health` | Estado del servidor y la base de datos |

Ejemplo de juego (JSON):
```json
{
  "titulo": "Elden Ring",
  "plataforma": "PC",
  "genero": "RPG",
  "precio": 199.9,
  "stock": 6,
  "rating": 5,
  "lanzamiento": 2022,
  "descripcion": "RPG de mundo abierto",
  "imagenUrl": ""
}
```

## Cómo correr el backend en local
```bash
cd backend
npm install
cp .env.example .env      # y pegar la cadena de MongoDB Atlas
npm run seed              # carga 8 juegos de ejemplo
npm run dev               # http://localhost:3000
```

## Cómo correr la app
1. En `app/lib/config/api_config.dart` poner la URL de la API (Render) en `baseUrl`.
2. Prender el emulador de Android.
3. ```bash
   cd app
   flutter pub get
   flutter run
   ```
> Si la API corre en tu PC y usas el emulador, la URL es `http://10.0.2.2:3000`.
