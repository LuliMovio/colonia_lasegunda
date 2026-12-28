import express, { Router } from 'express';
import path from 'path';
import { fileURLToPath } from 'url';
import { requerirRol, verificarToken } from '../middleware/auth.middleware.js';
import { exigirGrupo } from '../services/asignacion.service.js';
import { ruta } from '../utils/errores.js';

const carpeta = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../uploads');
const estaticos = express.static(path.join(carpeta, 'grupos'), { fallthrough: false });

// Son fotos de menores: solo las ve administración y el docente del grupo.
const router = Router();
router.use(verificarToken, requerirRol('admin', 'profesor'));
router.get('/grupos/:idGrupo/:archivo', ruta(async (req, res) => {
  if (req.usuario.rol === 'profesor') await exigirGrupo(req.usuario, req.params.idGrupo);
  req.url = req.url.replace(/^\/grupos/, '');
  estaticos(req, res, () => res.status(404).json({ mensaje: 'Archivo no encontrado.' }));
}, 'No se pudo abrir el archivo.'));

export default router;
