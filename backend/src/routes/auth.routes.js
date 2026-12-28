import { Router } from 'express';
import { login, perfil } from '../controllers/auth.controller.js';
import { verificarToken } from '../middleware/auth.middleware.js';
import { limitarIntentos } from '../middleware/intentos.middleware.js';

const router = Router();

router.post('/login', limitarIntentos, login);
router.get('/perfil', verificarToken, perfil);

export default router;
