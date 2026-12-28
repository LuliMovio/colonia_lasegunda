import jwt from 'jsonwebtoken';
import { JWT_SECRET } from '../utils/jwt.js';
import { obtenerPorEmail } from '../services/usuario.service.js';

// El token solo dice quién es. El rol y si sigue activo se leen de la base en
// cada pedido, para que una baja o un cambio de rol corte el acceso en el acto.
export async function verificarToken(req, res, next) {
  const header = req.headers.authorization;

  if (!header || !header.startsWith('Bearer ')) {
    return res.status(401).json({ mensaje: 'Token no proporcionado.' });
  }

  let payload;
  try {
    payload = jwt.verify(header.slice(7), JWT_SECRET);
  } catch (_error) {
    return res.status(401).json({ mensaje: 'Token inválido o expirado.' });
  }

  try {
    const cuenta = await obtenerPorEmail(payload.email);
    if (!cuenta || !cuenta.activo || cuenta.id_usuario !== payload.idUsuario) {
      return res.status(401).json({ mensaje: 'Tu sesión ya no es válida. Volvé a ingresar.' });
    }

    req.usuario = {
      idUsuario: cuenta.id_usuario,
      id: cuenta.id_personal || cuenta.dni_colono,
      idPersonal: cuenta.id_personal,
      email: cuenta.email,
      rol: cuenta.rol_app,
      nombre: cuenta.nombre,
      apellido: cuenta.apellido,
      dni: cuenta.dni,
      activo: true,
    };
  } catch (error) {
    console.error('No se pudo verificar la sesión:', error);
    return res.status(500).json({ mensaje: 'No se pudo verificar la sesión.' });
  }
  return next();
}

export function requerirRol(...rolesPermitidos) {
  return (req, res, next) => {
    if (!req.usuario || !rolesPermitidos.includes(req.usuario.rol)) {
      return res.status(403).json({ mensaje: 'No tenés permisos para realizar esta acción.' });
    }
    next();
  };
}
