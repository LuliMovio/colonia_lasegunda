import { login as loginService } from '../services/auth.service.js';

export async function login(req, res) {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({ mensaje: 'Email y contraseña son obligatorios.' });
    }

    const resultado = await loginService(email, password);
    return res.json(resultado);
  } catch (error) {
    const status = error.status || 500;
    return res.status(status).json({ mensaje: error.message || 'Error al iniciar sesión.' });
  }
}

export async function perfil(req, res) {
  return res.json({ usuario: req.usuario });
}
