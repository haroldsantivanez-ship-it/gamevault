const { Router } = require('express');
const c = require('../controllers/juegoController');

/**
 * RUTAS: une cada URL + método HTTP con su función del controlador
 */
const router = Router();

router.get('/meta/opciones', c.opciones); // va antes de /:id
router.get('/', c.listar); //        READ (todos)
router.get('/:id', c.obtener); //    READ (uno)
router.post('/', c.crear); //        CREATE
router.put('/:id', c.actualizar); // UPDATE
router.delete('/:id', c.eliminar); // DELETE

module.exports = router;
