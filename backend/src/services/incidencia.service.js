import db from '../../db.js';
import { errorHttp } from '../utils/errores.js';
import { exigirGrupo, fichaDocente, gruposDe, recorridosDe } from './asignacion.service.js';

export const CLASES = ['novedad', 'incidencia'];
export const CATEGORIAS = ['transporte', 'asistencia', 'retiros', 'salud', 'objetos', 'general'];
export const ESTADOS = ['abierta', 'en_seguimiento', 'cerrada'];

const CAMPOS = `
  SELECT i.id_incidencia AS id, i.clase, i.categoria, i.descripcion, i.estado,
         i.comunicado_a AS comunicadoA, i.dni_colono AS dniColono, i.id_grupo AS idGrupo,
         i.id_recorrido AS idRecorrido, i.autor_nombre AS autor,
         DATE_FORMAT(i.ocurrida_en, '%Y-%m-%d %H:%i') AS ocurridaEn,
         DATE_FORMAT(i.creado_en, '%Y-%m-%d %H:%i') AS creadoEn,
         CONCAT(c.apellido, ', ', c.nombre) AS colono, g.nombre AS grupo, r.numero AS recorrido
    FROM app_incidencia i
    LEFT JOIN colono c ON c.dni = i.dni_colono
    LEFT JOIN grupo g ON g.id_grupo = i.id_grupo
    LEFT JOIN recorrido r ON r.id_recorrido = i.id_recorrido`;

function mapear(fila) {
  return { ...fila, dniColono: fila.dniColono == null ? null : String(fila.dniColono) };
}

function opcion(valor, permitidas, mensaje) {
  if (!permitidas.includes(valor)) throw errorHttp(mensaje);
  return valor;
}

function texto(valor, mensaje, maximo = 5000) {
  const limpio = String(valor ?? '').trim();
  if (!limpio) throw errorHttp(mensaje);
  if (limpio.length > maximo) throw errorHttp(`El texto no puede superar los ${maximo} caracteres.`);
  return limpio;
}

function fechaHora(valor) {
  const partes = /^(\d{4}-\d{2}-\d{2})[ T](\d{2}:\d{2})$/.exec(String(valor ?? ''));
  const iso = partes && `${partes[1]}T${partes[2]}:00.000Z`;
  const fecha = iso && new Date(iso);
  if (!fecha || Number.isNaN(fecha.getTime()) || fecha.toISOString() !== iso) {
    throw errorHttp('Indicá cuándo ocurrió, con formato AAAA-MM-DD HH:MM.');
  }
  return `${partes[1]} ${partes[2]}:00`;
}

// Dirección/administración ve todo. El resto ve lo que cargó y lo que
// corresponde a los grupos o recorridos que tiene a cargo.
async function alcance(usuario) {
  if (usuario.rol === 'admin') return { sql: '1 = 1', valores: [] };

  const condiciones = ['i.id_autor = ?'];
  const valores = [usuario.idUsuario];
  if (usuario.rol === 'profesor') {
    const ids = (await gruposDe(usuario.idPersonal)).map((g) => g.id);
    if (ids.length) {
      condiciones.push('i.id_grupo IN (?)');
      valores.push(ids);
    }
  }
  if (usuario.rol === 'coordinador') {
    const ids = (await recorridosDe(usuario.idPersonal)).map((r) => r.idRecorrido);
    if (ids.length) {
      condiciones.push("(i.id_recorrido IN (?) AND i.categoria = 'transporte')");
      valores.push(ids);
    }
  }
  return { sql: `(${condiciones.join(' OR ')})`, valores };
}

export async function listar(usuario, { estado } = {}) {
  const { sql, valores } = await alcance(usuario);
  let filtro = '';
  if (estado) {
    filtro = ' AND i.estado = ?';
    valores.push(opcion(estado, ESTADOS, 'Estado inválido.'));
  }
  const [filas] = await db.query(
    `${CAMPOS} WHERE ${sql}${filtro} ORDER BY i.ocurrida_en DESC, i.id_incidencia DESC LIMIT 200`,
    valores
  );
  return filas.map(mapear);
}

export async function obtener(usuario, id) {
  const { sql, valores } = await alcance(usuario);
  const [filas] = await db.query(`${CAMPOS} WHERE ${sql} AND i.id_incidencia = ?`, [...valores, id]);
  if (!filas.length) throw errorHttp('Registro no encontrado.', 404);

  const [seguimiento] = await db.query(
    `SELECT id_seguimiento AS id, texto, estado_nuevo AS estadoNuevo, autor_nombre AS autor,
            DATE_FORMAT(creado_en, '%Y-%m-%d %H:%i') AS creadoEn
       FROM app_incidencia_seguimiento WHERE id_incidencia = ? ORDER BY id_seguimiento`,
    [id]
  );
  return { ...mapear(filas[0]), seguimiento };
}

// Resuelve a qué colono, grupo o recorrido corresponde, solo dentro de lo que
// la persona tiene a cargo.
async function resolverVinculos(usuario, data) {
  const dni = data.dniColono ? String(data.dniColono).trim() : null;
  const idGrupo = data.idGrupo ? Number(data.idGrupo) : null;
  const idRecorrido = data.idRecorrido ? Number(data.idRecorrido) : null;

  if (usuario.rol === 'profesor') {
    if (idRecorrido) throw errorHttp('No podés asociar un recorrido.', 403);
    if (dni) return { dni, idGrupo: (await fichaDocente(usuario, dni)).idGrupo, idRecorrido: null };
    if (!idGrupo) throw errorHttp('Elegí el grupo o el colono.');
    await exigirGrupo(usuario, idGrupo);
    return { dni: null, idGrupo, idRecorrido: null };
  }

  if (usuario.rol === 'coordinador') {
    if (dni || idGrupo) throw errorHttp('No podés asociar un colono o grupo.', 403);
    if (idRecorrido) {
      const propios = await recorridosDe(usuario.idPersonal);
      if (!propios.some((r) => r.idRecorrido === idRecorrido)) {
        throw errorHttp('Ese recorrido no está a tu cargo.', 403);
      }
    }
    return { dni: null, idGrupo: null, idRecorrido };
  }

  const existe = async (sql, valor, mensaje) => {
    const [filas] = await db.query(sql, [valor]);
    if (!filas.length) throw errorHttp(mensaje, 404);
  };
  if (dni) await existe('SELECT dni FROM colono WHERE dni = ?', dni, 'Colono no encontrado.');
  if (idGrupo) await existe('SELECT id_grupo FROM grupo WHERE id_grupo = ?', idGrupo, 'Grupo no encontrado.');
  if (idRecorrido) {
    await existe('SELECT id_recorrido FROM recorrido WHERE id_recorrido = ?', idRecorrido, 'Recorrido no encontrado.');
  }
  return { dni, idGrupo, idRecorrido };
}

function nombreDe(usuario) {
  return `${usuario.nombre} ${usuario.apellido}`.trim();
}

export async function crear(usuario, data) {
  const clase = opcion(data.clase, CLASES, 'Indicá si es una novedad o una incidencia.');
  const categoria = opcion(data.categoria, CATEGORIAS, 'Elegí una categoría.');
  const descripcion = texto(data.descripcion, 'Contá qué pasó.');
  const ocurridaEn = fechaHora(data.ocurridaEn);
  const comunicadoA = data.comunicadoA ? texto(data.comunicadoA, '', 255) : null;
  const { dni, idGrupo, idRecorrido } = await resolverVinculos(usuario, data);

  const [resultado] = await db.query(
    `INSERT INTO app_incidencia
       (clase, categoria, descripcion, comunicado_a, ocurrida_en, dni_colono, id_grupo, id_recorrido,
        id_autor, autor_nombre)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [clase, categoria, descripcion, comunicadoA, ocurridaEn, dni, idGrupo, idRecorrido,
      usuario.idUsuario, nombreDe(usuario)]
  );
  return obtener(usuario, resultado.insertId);
}

export async function agregarSeguimiento(usuario, id, data) {
  await obtener(usuario, id);
  const detalle = texto(data.texto, 'Escribí el seguimiento.');
  const estado = data.estado ? opcion(data.estado, ESTADOS, 'Estado inválido.') : null;
  if (estado && usuario.rol !== 'admin') {
    throw errorHttp('Solo administración puede cambiar el estado.', 403);
  }

  const conexion = await db.getConnection();
  try {
    await conexion.beginTransaction();
    await conexion.query(
      `INSERT INTO app_incidencia_seguimiento (id_incidencia, texto, estado_nuevo, id_autor, autor_nombre)
       VALUES (?, ?, ?, ?, ?)`,
      [id, detalle, estado, usuario.idUsuario, nombreDe(usuario)]
    );
    if (estado) {
      await conexion.query('UPDATE app_incidencia SET estado = ? WHERE id_incidencia = ?', [estado, id]);
    }
    await conexion.commit();
  } catch (error) {
    await conexion.rollback();
    throw error;
  } finally {
    conexion.release();
  }
  return obtener(usuario, id);
}
