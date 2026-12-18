import {
  listarPorRol,
  obtenerPorId,
  crearUsuario,
  actualizarUsuario,
  eliminarUsuario,
} from '../services/usuario.service.js';

function manejarError(res, error, fallback) {
  if (error?.code === 'ER_DUP_ENTRY') {
    return res.status(409).json({ mensaje: 'El email o DNI ya está registrado.' });
  }
  if (error?.code === 'ER_ROW_IS_REFERENCED_2' || error?.code === 'ER_ROW_IS_REFERENCED') {
    return res.status(409).json({
      mensaje: 'No se puede eliminar: el registro tiene otros datos asociados.',
    });
  }
  const status = error.status || 500;
  return res.status(status).json({ mensaje: error.message || fallback });
}

function validarCamposObligatorios(body, esCreacion = true, rol = null) {
  const requeridos = ['nombre', 'apellido', 'dni', 'email'];
  if (esCreacion) requeridos.push('password');
  if (rol === 'colono' && esCreacion) {
    requeridos.push('fechaNacimiento', 'direccion');
  }

  for (const campo of requeridos) {
    if (!body[campo] || String(body[campo]).trim() === '') {
      return `El campo "${campo}" es obligatorio.`;
    }
  }
  return null;
}

export function crearControladorRol(rol) {
  return {
    listar: async (_req, res) => {
      try {
        const usuarios = await listarPorRol(rol);
        return res.json(usuarios);
      } catch (error) {
        return manejarError(res, error, 'Error al listar usuarios.');
      }
    },

    obtener: async (req, res) => {
      try {
        const usuario = await obtenerPorId(req.params.id, rol);
        if (!usuario) {
          return res.status(404).json({ mensaje: 'Usuario no encontrado.' });
        }
        return res.json(usuario);
      } catch (error) {
        return manejarError(res, error, 'Error al obtener el usuario.');
      }
    },

    crear: async (req, res) => {
      try {
        const errorValidacion = validarCamposObligatorios(req.body, true, rol);
        if (errorValidacion) {
          return res.status(400).json({ mensaje: errorValidacion });
        }
        const usuario = await crearUsuario(req.body, rol);
        return res.status(201).json(usuario);
      } catch (error) {
        return manejarError(res, error, 'Error al crear el usuario.');
      }
    },

    actualizar: async (req, res) => {
      try {
        const errorValidacion = validarCamposObligatorios(req.body, false, rol);
        if (errorValidacion) {
          return res.status(400).json({ mensaje: errorValidacion });
        }
        const usuario = await actualizarUsuario(req.params.id, req.body, rol);
        if (!usuario) {
          return res.status(404).json({ mensaje: 'Usuario no encontrado.' });
        }
        return res.json(usuario);
      } catch (error) {
        return manejarError(res, error, 'Error al actualizar el usuario.');
      }
    },

    eliminar: async (req, res) => {
      try {
        const eliminado = await eliminarUsuario(req.params.id, rol);
        if (!eliminado) {
          return res.status(404).json({ mensaje: 'Usuario no encontrado.' });
        }
        return res.json({ mensaje: 'Usuario eliminado correctamente.' });
      } catch (error) {
        return manejarError(res, error, 'Error al eliminar el usuario.');
      }
    },
  };
}
