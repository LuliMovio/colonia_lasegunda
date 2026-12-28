import mysql from 'mysql2';
import { opcionesConexion } from './src/utils/conexion.js';

const pool = mysql.createPool({
  ...opcionesConexion(),
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
});

const db = pool.promise();

pool.getConnection((err, connection) => {
  if (err) {
    console.error('Error al conectar a la base de datos:', err.message);
  } else {
    console.log('Conectado a la base de datos MySQL.');
    connection.release();
  }
});

export default db;
