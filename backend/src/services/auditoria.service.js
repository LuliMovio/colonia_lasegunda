import db from '../../db.js';

export async function registrar(usuario, accion, recurso, detalle = null) {
  try {
    const { password, ...datos } = detalle || {};
    if (password) datos.cambioContrasena = true;
    await db.query(
      `INSERT INTO app_auditoria (id_usuario, usuario_nombre, rol_app, accion, recurso, detalle)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [
        usuario.idUsuario,
        `${usuario.nombre} ${usuario.apellido}`.trim(),
        usuario.rol,
        accion,
        recurso.slice(0, 255),
        Object.keys(datos).length ? JSON.stringify(datos) : null,
      ]
    );
  } catch (error) {
    // El cambio ya se hizo: avisar en el servidor sin devolver un error falso.
    console.error('No se pudo registrar la auditoría:', error.message);
  }
}

export async function listar({ recurso, antesDe } = {}) {
  const filtros = [];
  const valores = [];
  if (recurso) {
    filtros.push('recurso LIKE ?');
    valores.push(`${String(recurso).replace(/[\\%_]/g, '\\$&')}%`);
  }
  if (Number(antesDe) > 0) {
    filtros.push('id_auditoria < ?');
    valores.push(Number(antesDe));
  }
  const [filas] = await db.query(
    `SELECT id_auditoria AS id, usuario_nombre AS usuario, rol_app AS rol, accion, recurso, detalle,
            DATE_FORMAT(fecha_hora, '%Y-%m-%d %H:%i') AS fechaHora
       FROM app_auditoria
       ${filtros.length ? `WHERE ${filtros.join(' AND ')}` : ''}
      ORDER BY id_auditoria DESC
      LIMIT 100`,
    valores
  );
  return filas;
}
