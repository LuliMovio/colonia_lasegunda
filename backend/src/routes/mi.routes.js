import { Router } from 'express';
import { requerirRol, verificarToken } from '../middleware/auth.middleware.js';
import { registrar } from '../services/auditoria.service.js';
import {
  colonosDeGrupo,
  exigirGrupo,
  fichaDocente,
  gruposDe,
  recorridosDe,
} from '../services/asignacion.service.js';
import { ruta } from '../utils/errores.js';

const router = Router();
router.use(verificarToken);

router.get('/grupos', requerirRol('profesor'), ruta(async (req, res) => {
  res.json(await gruposDe(req.usuario.idPersonal));
}, 'No se pudieron cargar tus grupos.'));

router.get('/grupos/:id/colonos', requerirRol('profesor'), ruta(async (req, res) => {
  await exigirGrupo(req.usuario, req.params.id);
  res.json(await colonosDeGrupo(req.params.id));
}, 'No se pudo cargar el grupo.'));

router.get('/colonos/:dni', requerirRol('profesor'), ruta(async (req, res) => {
  const ficha = await fichaDocente(req.usuario, req.params.dni);
  await registrar(req.usuario, 'consultar', `colonos/${ficha.dni}`);
  res.json(ficha);
}, 'No se pudo cargar la ficha.'));

router.get('/recorridos', requerirRol('coordinador'), ruta(async (req, res) => {
  res.json(await recorridosDe(req.usuario.idPersonal));
}, 'No se pudieron cargar tus recorridos.'));

export default router;
