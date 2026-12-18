import { Router } from 'express';
import { estadisticas } from '../controllers/estadisticas.controller.js';
import { verificarToken, requerirRol } from '../middleware/auth.middleware.js';

const router = Router();

router.use(verificarToken, requerirRol('admin'));
router.get('/', estadisticas);

export default router;
