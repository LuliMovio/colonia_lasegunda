import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { JWT_SECRET } from '../utils/jwt.js';
import { obtenerPorEmail } from './usuario.service.js';

export async function login(email, password) {
  const usuario = await obtenerPorEmail(email);

  if (!usuario || !usuario.activo) {
    const error = new Error('Credenciales inválidas.');
    error.status = 401;
    throw error;
  }

  const passwordOk = await bcrypt.compare(String(password || ''), usuario.password_hash);
  if (!passwordOk) {
    const error = new Error('Credenciales inválidas.');
    error.status = 401;
    throw error;
  }

  const payload = {
    idUsuario: usuario.id_usuario,
    id: usuario.id_personal || usuario.dni_colono,
    email: usuario.email,
    rol: usuario.rol_app,
    nombre: usuario.nombre,
    apellido: usuario.apellido,
  };

  const token = jwt.sign(payload, JWT_SECRET, {
    expiresIn: process.env.JWT_EXPIRES_IN || '8h',
  });

  return {
    token,
    usuario: {
      id: payload.id,
      nombre: usuario.nombre,
      apellido: usuario.apellido,
      dni: usuario.dni,
      email: usuario.email,
      telefono: null,
      rol: usuario.rol_app,
      activo: true,
    },
  };
}
