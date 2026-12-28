import { Router } from 'express';
import { auditar } from '../middleware/auditoria.middleware.js';
import { requerirRol, verificarToken } from '../middleware/auth.middleware.js';
import * as servicio from '../services/incidencia.service.js';
import { ruta } from '../utils/errores.js';

const router = Router();
router.use(verificarToken, requerirRol('admin', 'profesor', 'coordinador'), auditar);

router.get('/', ruta(async (req, res) => {
  res.json(await servicio.listar(req.usuario, req.query));
}, 'No se pudieron cargar las novedades.'));

router.get('/:id', ruta(async (req, res) => {
  res.json(await servicio.obtener(req.usuario, req.params.id));
}, 'No se pudo cargar el registro.'));

router.post('/', ruta(async (req, res) => {
  res.status(201).json(await servicio.crear(req.usuario, req.body || {}));
}, 'No se pudo guardar el registro.'));

router.post('/:id/seguimiento', ruta(async (req, res) => {
  res.status(201).json(
    await servicio.agregarSeguimiento(req.usuario, req.params.id, req.body || {})
  );
}, 'No se pudo guardar el seguimiento.'));

export default router;
