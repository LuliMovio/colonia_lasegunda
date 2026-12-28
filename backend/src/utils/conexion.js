import dotenv from 'dotenv';

dotenv.config({ quiet: true });

export function opcionesConexion() {
  return {
    host: process.env.DB_HOST || 'localhost',
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'colonia_lasegunda',
    port: Number(process.env.DB_PORT) || 3306,
  };
}
