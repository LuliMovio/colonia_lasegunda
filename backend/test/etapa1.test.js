import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { after, before, test } from 'node:test';
import jwt from 'jsonwebtoken';
import { prepararBase } from './preparar.js';

let servidor, base, db;
const token = {};

async function pedir(quien, metodo, ruta, cuerpo) {
  const r = await fetch(`${base}${ruta}`, {
    method: metodo,
    headers: {
      'Content-Type': 'application/json',
      ...(token[quien] ? { Authorization: `Bearer ${token[quien]}` } : {}),
    },
    body: cuerpo ? JSON.stringify(cuerpo) : undefined,
  });
  const texto = await r.text();
  let datos = texto;
  try { datos = JSON.parse(texto); } catch { /* no es JSON */ }
  return { estado: r.status, datos };
}

const registro = (extra = {}) => ({
  clase: 'incidencia', categoria: 'salud', descripcion: 'Se raspó la rodilla',
  ocurridaEn: '2026-12-28 10:30', ...extra,
});

before(async () => {
  await prepararBase();
  const app = (await import('../src/app.js')).default;
  db = (await import('../db.js')).default;
  servidor = await new Promise((ok) => { const s = app.listen(0, () => ok(s)); });
  base = `http://127.0.0.1:${servidor.address().port}`;
  const cuentas = {
    admin: ['admin@colonia.com', 'admin123'], ana: ['ana@ejemplo.test', 'prueba123'],
    bruno: ['bruno@ejemplo.test', 'prueba123'], carla: ['carla@ejemplo.test', 'prueba123'],
    mateo: ['mateo@ejemplo.test', 'prueba123'],
  };
  for (const [quien, [email, password]] of Object.entries(cuentas)) {
    const r = await pedir(null, 'POST', '/api/auth/login', { email, password });
    assert.equal(r.estado, 200, `${quien}: ${JSON.stringify(r.datos)}`);
    token[quien] = r.datos.token;
  }
});

after(async () => {
  await new Promise((ok) => servidor.close(ok));
  await db.end();
});

test('las pantallas de administración existentes siguen andando y cerradas al resto', async () => {
  for (const ruta of ['/api/estadisticas', '/api/temporadas', '/api/temporadas/1', '/api/colonos', '/api/profesores', '/api/auditoria']) {
    assert.equal((await pedir('admin', 'GET', ruta)).estado, 200, ruta);
    for (const quien of ['ana', 'carla', 'mateo']) {
      assert.equal((await pedir(quien, 'GET', ruta)).estado, 403, `${quien} ${ruta}`);
    }
    assert.equal((await pedir(null, 'GET', ruta)).estado, 401, ruta);
  }
});

test('el docente ve solo su grupo y las fichas de su grupo', async () => {
  const grupos = await pedir('ana', 'GET', '/api/mi/grupos');
  assert.deepEqual(grupos.datos.map((g) => g.id), [1]);
  const colonos = await pedir('ana', 'GET', '/api/mi/grupos/1/colonos');
  assert.deepEqual(colonos.datos.map((c) => c.dni), ['80000001', '80000002']);
  assert.equal('datosInteres' in colonos.datos[0], false);
  assert.equal((await pedir('ana', 'GET', '/api/mi/grupos/2/colonos')).estado, 403);

  const ficha = await pedir('ana', 'GET', '/api/mi/colonos/80000001');
  assert.equal(ficha.datos.datosInteres, 'Alergia al maní');
  assert.equal(ficha.datos.contactos[0].telefono, '000-0001');
  assert.equal((await pedir('ana', 'GET', '/api/mi/colonos/80000003')).estado, 403);
  assert.equal((await pedir('carla', 'GET', '/api/mi/colonos/80000001')).estado, 403);

  const aud = await pedir('admin', 'GET', '/api/auditoria?recurso=colonos/80000001');
  assert.equal(aud.datos[0].accion, 'consultar');
  assert.equal(aud.datos[0].usuario, 'Ana Ríos');
});

test('una asignación terminada quita el acceso', async () => {
  await db.query('UPDATE asignacion_docente SET hasta = CURDATE() - INTERVAL 1 DAY WHERE id_personal = 12');
  assert.deepEqual((await pedir('bruno', 'GET', '/api/mi/grupos')).datos, []);
  assert.equal((await pedir('bruno', 'GET', '/api/mi/colonos/80000003')).estado, 403);
  await db.query('UPDATE asignacion_docente SET hasta = NULL WHERE id_personal = 12');
});

test('el coordinador ve solo sus recorridos', async () => {
  const r = await pedir('carla', 'GET', '/api/mi/recorridos');
  assert.deepEqual(r.datos.map((x) => x.idRecorrido), [1]);
  assert.equal(r.datos[0].zona, 'Zona Norte');
  assert.equal((await pedir('ana', 'GET', '/api/mi/recorridos')).estado, 403);
});

test('incidencias: alcance por perfil, seguimiento y cierre', async () => {
  const alta = await pedir('ana', 'POST', '/api/incidencias', registro({ dniColono: '80000001' }));
  assert.equal(alta.estado, 201, JSON.stringify(alta.datos));
  assert.equal(alta.datos.grupo, '6 y 7');
  assert.equal(alta.datos.estado, 'abierta');
  const url = `/api/incidencias/${alta.datos.id}`;

  assert.equal((await pedir('admin', 'GET', url)).estado, 200);
  assert.equal((await pedir('bruno', 'GET', url)).estado, 404);
  assert.equal((await pedir('carla', 'GET', url)).estado, 404);
  assert.equal((await pedir('mateo', 'GET', '/api/incidencias')).estado, 403);
  assert.deepEqual((await pedir('bruno', 'GET', '/api/incidencias')).datos, []);

  assert.equal((await pedir('bruno', 'POST', `${url}/seguimiento`, { texto: 'x' })).estado, 404);
  assert.equal((await pedir('ana', 'POST', `${url}/seguimiento`, { texto: 'Mejor', estado: 'cerrada' })).estado, 403);
  assert.equal((await pedir('ana', 'POST', `${url}/seguimiento`, { texto: 'Se lavó' })).estado, 201);
  const cierre = await pedir('admin', 'POST', `${url}/seguimiento`, { texto: 'Familia avisada', estado: 'cerrada' });
  assert.equal(cierre.datos.estado, 'cerrada');
  assert.deepEqual(cierre.datos.seguimiento.map((s) => s.autor), ['Ana Ríos', 'Admin Principal']);
});

test('incidencias: rechaza vínculos ajenos y datos inválidos', async () => {
  const casos = [
    ['ana', { dniColono: '80000003' }, 403], ['ana', { idGrupo: 2 }, 403], ['ana', {}, 400],
    ['ana', { idGrupo: 1, idRecorrido: 1 }, 403],
    ['carla', { idRecorrido: 2 }, 403], ['carla', { dniColono: '80000001' }, 403],
    ['admin', { dniColono: '1' }, 404],
    ['admin', { ocurridaEn: '2026-02-31 10:00' }, 400], ['admin', { ocurridaEn: '2026-02-01 25:99' }, 400],
    ['admin', { categoria: 'otra' }, 400], ['admin', { descripcion: '  ' }, 400],
  ];
  for (const [quien, extra, esperado] of casos) {
    const r = await pedir(quien, 'POST', '/api/incidencias', registro(extra));
    assert.equal(r.estado, esperado, `${quien} ${JSON.stringify(extra)}`);
  }
  assert.equal(
    (await pedir('carla', 'POST', '/api/incidencias', registro({ categoria: 'transporte', idRecorrido: 1 }))).estado, 201
  );
});

test('no se puede borrar un colono con historial, y no pierde su acceso', async () => {
  assert.equal((await pedir('admin', 'DELETE', '/api/colonos/80000001')).estado, 409);
  const [[fila]] = await db.query('SELECT COUNT(*) AS n FROM usuario WHERE dni_colono = 80000001');
  assert.equal(fila.n, 1);
});

test('la auditoría registra cambios sin guardar contraseñas', async () => {
  const alta = await pedir('admin', 'POST', '/api/profesores', {
    nombre: 'Dora', apellido: 'Prueba', dni: '90000099', email: 'dora@ejemplo.test', password: 'secreta99',
  });
  assert.equal(alta.estado, 201);
  const [[fila]] = await db.query("SELECT detalle FROM app_auditoria WHERE recurso = 'profesores' ORDER BY id_auditoria DESC LIMIT 1");
  assert.equal(fila.detalle.email, 'dora@ejemplo.test');
  assert.equal(JSON.stringify(fila.detalle).includes('secreta99'), false);
});

test('las fotos exigen sesión y pertenecer al grupo', async () => {
  const dir = path.resolve(import.meta.dirname, '../uploads/grupos/1');
  const archivo = path.join(dir, 'prueba-automatica.txt');
  fs.mkdirSync(dir, { recursive: true });
  fs.writeFileSync(archivo, 'ok');
  try {
    const url = '/uploads/grupos/1/prueba-automatica.txt';
    assert.equal((await pedir(null, 'GET', url)).estado, 401);
    assert.equal((await pedir('bruno', 'GET', url)).estado, 403);
    assert.equal((await pedir('ana', 'GET', url)).datos, 'ok');
    assert.equal((await pedir('admin', 'GET', url)).estado, 200);
    assert.equal((await pedir('admin', 'GET', '/uploads/grupos/1/..%2F..%2F..%2Fpackage.json')).estado >= 400, true);
  } finally {
    fs.unlinkSync(archivo);
  }
});

test('sesiones: rechaza el secreto público y corta al dar de baja', async () => {
  for (const secreto of ['secreto_desarrollo', 'cambiar_este_secreto_por_uno_seguro']) {
    token.falso = jwt.sign({ idUsuario: 1, email: 'admin@colonia.com', rol: 'admin' }, secreto);
    assert.equal((await pedir('falso', 'GET', '/api/colonos')).estado, 401);
  }
  await db.query('UPDATE usuario SET activo = 0 WHERE id_usuario = 102');
  assert.equal((await pedir('bruno', 'GET', '/api/mi/grupos')).estado, 401);
});

test('frena los intentos repetidos de contraseña', async () => {
  const intento = () => pedir(null, 'POST', '/api/auth/login', { email: 'nadie@ejemplo.test', password: 'x' });
  for (let i = 0; i < 10; i += 1) assert.equal((await intento()).estado, 401);
  assert.equal((await intento()).estado, 429);
});
