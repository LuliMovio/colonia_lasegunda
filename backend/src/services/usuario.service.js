import bcrypt from 'bcryptjs';
import db from '../../db.js';

const ROLES_PERSONAL = {
  admin: 'ADMINISTRATIVO',
  coordinador: 'COORDINADOR',
  profesor: 'PROFESOR',
};

function rolSoportado(rol) {
  if (rol !== 'colono' && !ROLES_PERSONAL[rol]) {
    const error = new Error(`Rol no soportado: ${rol}`);
    error.status = 400;
    throw error;
  }
}

async function idRolPersonal(rol) {
  const [rows] = await db.query('SELECT id_rol FROM rol WHERE nombre = ? LIMIT 1', [
    ROLES_PERSONAL[rol],
  ]);
  if (rows.length === 0) {
    const error = new Error(`No existe el rol ${ROLES_PERSONAL[rol]} en la tabla rol.`);
    error.status = 500;
    throw error;
  }
  return rows[0].id_rol;
}

function errorValidacion(mensaje, status = 400) {
  const error = new Error(mensaje);
  error.status = status;
  return error;
}

function mapPersonal(row, rol) {
  return {
    id: row.id_personal,
    dni: String(row.dni),
    nombre: row.nombre,
    apellido: row.apellido,
    email: row.email || '',
    telefono: null,
    rol,
    activo: row.estado === 'ACTIVO',
  };
}

function mapColono(row) {
  return {
    id: Number(row.dni),
    dni: String(row.dni),
    nombre: row.nombre,
    apellido: row.apellido,
    email: row.email || '',
    telefono: row.telefono || null,
    rol: 'colono',
    activo: true,
    fechaNacimiento: row.fecha_nacimiento
      ? new Date(row.fecha_nacimiento).toISOString().slice(0, 10)
      : null,
    direccion: row.direccion || '',
    datosInteres: row.datos_interes || '',
  };
}

const SELECT_COLONO = `
  SELECT c.dni, c.nombre, c.apellido, c.fecha_nacimiento, c.direccion, c.datos_interes,
         MAX(r.email) AS email, MAX(r.telefono) AS telefono
  FROM colono c
  LEFT JOIN colono_responsable cr ON cr.dni_colono = c.dni
  LEFT JOIN responsable r ON r.id_responsable = cr.id_responsable
`;

const SELECT_PERSONAL = `
  SELECT p.id_personal, p.dni, p.nombre, p.apellido, p.estado, u.email
  FROM personal p
  JOIN personal_rol pr ON pr.id_personal = p.id_personal
  JOIN rol r ON r.id_rol = pr.id_rol
  LEFT JOIN usuario u ON u.id_personal = p.id_personal AND u.rol_app = ?
`;

export async function listarPorRol(rol) {
  rolSoportado(rol);

  if (rol === 'colono') {
    const [rows] = await db.query(
      `${SELECT_COLONO} GROUP BY c.dni, c.nombre, c.apellido, c.fecha_nacimiento, c.direccion, c.datos_interes
       ORDER BY c.apellido, c.nombre`
    );
    return rows.map(mapColono);
  }

  const [rows] = await db.query(
    `${SELECT_PERSONAL} WHERE r.nombre = ? AND p.estado = 'ACTIVO'
     ORDER BY p.apellido, p.nombre`,
    [rol, ROLES_PERSONAL[rol]]
  );
  return rows.map((row) => mapPersonal(row, rol));
}

export async function obtenerPorId(id, rol = null) {
  if (rol) rolSoportado(rol);

  if (rol === 'colono') {
    const [rows] = await db.query(
      `${SELECT_COLONO} WHERE c.dni = ?
       GROUP BY c.dni, c.nombre, c.apellido, c.fecha_nacimiento, c.direccion, c.datos_interes
       LIMIT 1`,
      [id]
    );
    return rows.length ? mapColono(rows[0]) : null;
  }

  const filtroRol = rol || 'admin';
  const [rows] = await db.query(
    `${SELECT_PERSONAL} WHERE p.id_personal = ? AND r.nombre = ? LIMIT 1`,
    [filtroRol, id, ROLES_PERSONAL[filtroRol]]
  );
  return rows.length ? mapPersonal(rows[0], filtroRol) : null;
}

export async function obtenerPorEmail(email) {
  const [rows] = await db.query(
    `SELECT u.*,
            p.dni AS dni_personal, p.nombre AS nombre_personal,
            p.apellido AS apellido_personal, p.estado,
            c.dni AS dni_colono, c.nombre AS nombre_colono, c.apellido AS apellido_colono
     FROM usuario u
     LEFT JOIN personal p ON p.id_personal = u.id_personal
     LEFT JOIN colono c ON c.dni = u.dni_colono
     WHERE u.email = ? LIMIT 1`,
    [String(email || '').trim().toLowerCase()]
  );

  if (rows.length === 0) return null;
  const row = rows[0];

  return {
    id_usuario: row.id_usuario,
    email: row.email,
    password_hash: row.password_hash,
    rol_app: row.rol_app,
    activo: Boolean(row.activo) && row.estado !== 'INACTIVO',
    id_personal: row.id_personal,
    dni_colono: row.dni_colono,
    nombre: row.nombre_personal || row.nombre_colono || '',
    apellido: row.apellido_personal || row.apellido_colono || '',
    dni: row.dni_personal || row.dni_colono,
  };
}

async function crearCredencial(email, passwordPlano, rol, { idPersonal = null, dniColono = null } = {}) {
  if (!email) return;
  const [existentes] = await db.query('SELECT id_usuario FROM usuario WHERE email = ? LIMIT 1', [
    String(email).trim().toLowerCase(),
  ]);
  if (existentes.length > 0) {
    throw errorValidacion('El email ya está registrado.', 409);
  }

  const hash = await bcrypt.hash(String(passwordPlano), 10);
  await db.query(
    `INSERT INTO usuario (email, password_hash, rol_app, id_personal, dni_colono, activo)
     VALUES (?, ?, ?, ?, ?, ?)`,
    [
      String(email).trim().toLowerCase(),
      hash,
      rol,
      idPersonal,
      dniColono,
      true,
    ]
  );
}

export async function crearUsuario(data, rolForzado = null) {
  const rol = rolForzado || data.rol;
  rolSoportado(rol);

  if (!data.password || String(data.password).length < 6) {
    throw errorValidacion('La contraseña debe tener al menos 6 caracteres.');
  }

  if (rol === 'colono') {
    const fechaNacimiento = data.fechaNacimiento || data.fecha_nacimiento;
    const direccion = data.direccion;
    if (!fechaNacimiento) {
      throw errorValidacion('La fecha de nacimiento es obligatoria para colonos.');
    }
    if (!direccion || String(direccion).trim() === '') {
      throw errorValidacion('La dirección es obligatoria para colonos.');
    }

    await db.query(
      `INSERT INTO colono (dni, nombre, apellido, fecha_nacimiento, direccion, datos_interes)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [
        String(data.dni).trim(),
        data.nombre?.trim(),
        data.apellido?.trim(),
        fechaNacimiento,
        String(direccion).trim(),
        data.datosInteres || data.datos_interes || null,
      ]
    );

    await crearCredencial(data.email, data.password, rol, { dniColono: String(data.dni).trim() });
    return obtenerPorId(String(data.dni).trim(), rol);
  }

  const idRol = await idRolPersonal(rol);
  const estado = data.activo === false || data.activo === 0 ? 'INACTIVO' : 'ACTIVO';

  const [result] = await db.query(
    `INSERT INTO personal (dni, nombre, apellido, estado) VALUES (?, ?, ?, ?)`,
    [String(data.dni).trim(), data.nombre?.trim(), data.apellido?.trim(), estado]
  );
  const idPersonal = result.insertId;

  await db.query('INSERT INTO personal_rol (id_personal, id_rol) VALUES (?, ?)', [
    idPersonal,
    idRol,
  ]);

  await crearCredencial(data.email, data.password, rol, { idPersonal });
  return obtenerPorId(idPersonal, rol);
}

export async function actualizarUsuario(id, data, rolForzado = null) {
  const rol = rolForzado || data.rol || 'admin';
  rolSoportado(rol);
  const existente = await obtenerPorId(id, rol);
  if (!existente) return null;

  if (rol === 'colono') {
    const campos = [];
    const valores = [];

    const mapa = {
      nombre: data.nombre?.trim(),
      apellido: data.apellido?.trim(),
      fecha_nacimiento: data.fechaNacimiento || data.fecha_nacimiento,
      direccion: data.direccion?.trim(),
      datos_interes: data.datosInteres ?? data.datos_interes,
    };

    for (const [campo, valor] of Object.entries(mapa)) {
      if (valor !== undefined) {
        campos.push(`${campo} = ?`);
        valores.push(valor);
      }
    }

    if (campos.length) {
      valores.push(id);
      await db.query(`UPDATE colono SET ${campos.join(', ')} WHERE dni = ?`, valores);
    }
  } else {
    const campos = [];
    const valores = [];

    if (data.nombre !== undefined) {
      campos.push('nombre = ?');
      valores.push(data.nombre?.trim());
    }
    if (data.apellido !== undefined) {
      campos.push('apellido = ?');
      valores.push(data.apellido?.trim());
    }
    if (data.dni !== undefined) {
      campos.push('dni = ?');
      valores.push(String(data.dni).trim());
    }
    if (data.activo !== undefined) {
      campos.push('estado = ?');
      valores.push(data.activo === false || data.activo === 0 ? 'INACTIVO' : 'ACTIVO');
    }

    if (campos.length) {
      valores.push(id);
      await db.query(`UPDATE personal SET ${campos.join(', ')} WHERE id_personal = ?`, valores);
    }
  }

  const whereCredencial = rol === 'colono' ? 'dni_colono = ?' : 'id_personal = ?';
  const cambiosCredencial = [];
  const valoresCredencial = [];

  if (data.email !== undefined && data.email !== existente.email) {
    cambiosCredencial.push('email = ?');
    valoresCredencial.push(String(data.email).trim().toLowerCase());
  }
  if (data.password) {
    if (String(data.password).length < 6) {
      throw errorValidacion('La contraseña debe tener al menos 6 caracteres.');
    }
    const hash = await bcrypt.hash(String(data.password), 10);
    cambiosCredencial.push('password_hash = ?');
    valoresCredencial.push(hash);
  }
  if (data.activo !== undefined) {
    cambiosCredencial.push('activo = ?');
    valoresCredencial.push(data.activo === false || data.activo === 0 ? 0 : 1);
  }

  if (cambiosCredencial.length) {
    valoresCredencial.push(id);
    await db.query(
      `UPDATE usuario SET ${cambiosCredencial.join(', ')} WHERE ${whereCredencial}`,
      valoresCredencial
    );
  }

  return obtenerPorId(id, rol);
}

export async function eliminarUsuario(id, rolForzado = null) {
  const rol = rolForzado || 'admin';
  rolSoportado(rol);
  const existente = await obtenerPorId(id, rol);
  if (!existente) return false;

  // Todo o nada: si el colono tiene historial asociado, la base rechaza el
  // borrado y no deben perderse su acceso ni sus responsables.
  const conexion = await db.getConnection();
  try {
    await conexion.beginTransaction();
    if (rol === 'colono') {
      await conexion.query('DELETE FROM usuario WHERE dni_colono = ?', [id]);
      await conexion.query('DELETE FROM colono_responsable WHERE dni_colono = ?', [id]);
      await conexion.query('DELETE FROM colono WHERE dni = ?', [id]);
    } else {
      await conexion.query('DELETE FROM usuario WHERE id_personal = ?', [id]);
      await conexion.query("UPDATE personal SET estado = 'INACTIVO' WHERE id_personal = ?", [id]);
    }
    await conexion.commit();
  } catch (error) {
    await conexion.rollback();
    throw error;
  } finally {
    conexion.release();
  }

  return true;
}
