import { Router } from 'express';
import { requerirRol, verificarToken } from '../middleware/auth.middleware.js';
import { listar } from '../services/auditoria.service.js';
import { ruta } from '../utils/errores.js';

const router = Router();
router.use(verificarToken, requerirRol('admin'));
router.get('/', ruta(async (req, res) => {
  res.json(await listar(req.query));
}, 'No se pudo cargar la auditoría.'));

export default router;
