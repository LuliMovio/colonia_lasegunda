import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import path from 'path';
import { fileURLToPath } from 'url';

import authRoutes from './src/routes/auth.routes.js';
import adminRoutes from './src/routes/admin.routes.js';
import coordinadorRoutes from './src/routes/coordinador.routes.js';
import profesorRoutes from './src/routes/profesor.routes.js';
import colonoRoutes from './src/routes/colono.routes.js';
import estadisticasRoutes from './src/routes/estadisticas.routes.js';
import temporadaRoutes from './src/routes/temporada.routes.js';

dotenv.config();

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
const PORT = Number(process.env.PORT) || 3000;

app.use(cors());
app.use(express.json());
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

app.get('/api/health', (_req, res) => {
  res.json({ ok: true, nombre: 'Colonia La Segunda API' });
});

app.use('/api/auth', authRoutes);
app.use('/api/admins', adminRoutes);
app.use('/api/coordinadores', coordinadorRoutes);
app.use('/api/profesores', profesorRoutes);
app.use('/api/colonos', colonoRoutes);
app.use('/api/estadisticas', estadisticasRoutes);
app.use('/api/temporadas', temporadaRoutes);

app.use((req, res) => {
  res.status(404).json({ mensaje: `Ruta no encontrada: ${req.method} ${req.path}` });
});

app.listen(PORT, () => {
  console.log(`Servidor escuchando en http://localhost:${PORT}`);
});
