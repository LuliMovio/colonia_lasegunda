import { Router } from 'express';
import multer from 'multer';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';
import {
  actualizar,
  actualizarGrupo,
  asignarColonoManual,
  asignarColonos,
  asignarCoordinador,
  asignarDocente,
  crear,
  crearActividad,
  crearMedia,
  eliminar,
  eliminarActividad,
  eliminarMedia,
  listar,
  obtener,
  quitarColono,
  quitarCoordinador,
  quitarDocente,
} from '../controllers/temporada.controller.js';
import { requerirRol, verificarToken } from '../middleware/auth.middleware.js';
import { auditar } from '../middleware/auditoria.middleware.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const uploadsRoot = path.resolve(__dirname, '../../uploads');

const storage = multer.diskStorage({
  destination: (req, _file, cb) => {
    const dir = path.join(uploadsRoot, 'grupos', String(req.params.idGrupo || 'general'));
    fs.mkdirSync(dir, { recursive: true });
    cb(null, dir);
  },
  filename: (_req, file, cb) => {
    const ext = path.extname(file.originalname || '').toLowerCase();
    const safeExt = ext && ext.length <= 10 ? ext : '';
    cb(null, `${Date.now()}-${Math.round(Math.random() * 1e9)}${safeExt}`);
  },
});

function fileFilter(_req, file, cb) {
  const ok = /^(image|video)\//i.test(file.mimetype || '');
  cb(ok ? null : new Error('Solo se permiten archivos de imagen o video.'), ok);
}

const upload = multer({
  storage,
  fileFilter,
  limits: { fileSize: 25 * 1024 * 1024 },
});

const router = Router();

router.use(verificarToken, requerirRol('admin'), auditar);

router.get('/', listar);
router.get('/:id', obtener);
router.post('/', crear);
router.put('/:id', actualizar);
router.delete('/:id', eliminar);
router.put('/:id/grupos/:idGrupo', actualizarGrupo);
router.post('/:id/asignar-colonos', asignarColonos);

router.post('/:id/grupos/:idGrupo/colonos', asignarColonoManual);
router.delete('/:id/grupos/:idGrupo/colonos/:dni', quitarColono);

router.post('/:id/grupos/:idGrupo/docentes', asignarDocente);
router.delete('/:id/grupos/:idGrupo/docentes/:idAsignacion', quitarDocente);

router.post('/:id/coordinadores', asignarCoordinador);
router.delete('/:id/coordinadores/:idAsignacion', quitarCoordinador);

router.post('/:id/grupos/:idGrupo/actividades', crearActividad);
router.delete('/:id/grupos/:idGrupo/actividades/:idActividad', eliminarActividad);

router.post('/:id/grupos/:idGrupo/media', (req, res, next) => {
  upload.single('archivo')(req, res, (err) => {
    if (err) {
      const mensaje = err.message || 'No se pudo subir el archivo.';
      return res.status(400).json({ mensaje });
    }
    return crearMedia(req, res, next);
  });
});
router.delete('/:id/grupos/:idGrupo/media/:idMedia', eliminarMedia);

export default router;
