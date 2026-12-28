import { registrar } from '../services/auditoria.service.js';

const ACCIONES = { POST: 'crear', PUT: 'modificar', PATCH: 'modificar', DELETE: 'eliminar' };

// Deja constancia de cada cambio que terminó bien: quién, qué y con qué datos.
export function auditar(req, res, next) {
  const accion = ACCIONES[req.method];
  if (accion) {
    const recurso = `${req.baseUrl}${req.path}`.replace(/^\/api\//, '').replace(/\/$/, '');
    res.on('finish', () => {
      if (res.statusCode < 400) registrar(req.usuario, accion, recurso, req.body);
    });
  }
  next();
}
