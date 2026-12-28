import { Router } from 'express';
import { crearControladorRol } from '../controllers/usuario.controller.js';
import { verificarToken, requerirRol } from '../middleware/auth.middleware.js';
import { auditar } from '../middleware/auditoria.middleware.js';

export function crearRouterRol(rol) {
  const router = Router();
  const controller = crearControladorRol(rol);

  router.use(verificarToken, requerirRol('admin'), auditar);

  router.get('/', controller.listar);
  router.get('/:id', controller.obtener);
  router.post('/', controller.crear);
  router.put('/:id', controller.actualizar);
  router.delete('/:id', controller.eliminar);

  return router;
}
