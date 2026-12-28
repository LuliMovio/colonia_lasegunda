// Aplica un script SQL usando la misma conexión que la API (backend/.env).
// Uso: node sql/aplicar.js etapa1.sql
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';
import mysql from 'mysql2/promise';
import { opcionesConexion } from '../src/utils/conexion.js';

const carpeta = path.dirname(fileURLToPath(import.meta.url));
const archivo = path.basename(process.argv[2] || '');

if (!archivo.endsWith('.sql')) {
  console.error('Indicá el script a aplicar. Ejemplo: node sql/aplicar.js etapa1.sql');
  process.exit(1);
}

const conexion = await mysql.createConnection({ ...opcionesConexion(), multipleStatements: true });
try {
  await conexion.query(fs.readFileSync(path.join(carpeta, archivo), 'utf8'));
  console.log(`${archivo} aplicado.`);
} catch (error) {
  console.error(`No se pudo aplicar ${archivo}:`, error.message);
  process.exitCode = 1;
} finally {
  await conexion.end();
}
