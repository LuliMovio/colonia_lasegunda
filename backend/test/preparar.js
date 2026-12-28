// Arma desde cero una base de prueba. Se niega a tocar una que no termine en _prueba.
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';
import bcrypt from 'bcryptjs';
import mysql from 'mysql2/promise';
import { opcionesConexion } from '../src/utils/conexion.js';

const carpeta = path.dirname(fileURLToPath(import.meta.url));
const leer = (ruta) => fs.readFileSync(path.join(carpeta, ruta), 'utf8');

export async function prepararBase() {
  process.env.DB_NAME = process.env.DB_NAME_PRUEBA || 'colonia_prueba';
  const { database, ...opciones } = opcionesConexion();
  if (!/^\w+_prueba$/.test(database)) {
    throw new Error('El nombre de la base de prueba tiene que terminar en "_prueba".');
  }
  const conexion = await mysql.createConnection({ ...opciones, multipleStatements: true });
  try {
    await conexion.query(`DROP DATABASE IF EXISTS ${database}; CREATE DATABASE ${database}; USE ${database};`);
    await conexion.query(leer('base_prueba.sql'));
    await conexion.query(leer('../sql/schema.sql').replace(/^USE .*;$/m, ''));
    // Dos veces a propósito: tiene que poder repetirse sin romper nada.
    await conexion.query(leer('../sql/etapa1.sql'));
    await conexion.query(leer('../sql/etapa1.sql'));
    await conexion.query(leer('datos.sql').replaceAll('__HASH__', await bcrypt.hash('prueba123', 4)));
  } finally {
    await conexion.end();
  }
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  await prepararBase();
  console.log('Base de prueba lista.');
}
