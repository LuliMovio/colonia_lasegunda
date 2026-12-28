import dotenv from 'dotenv';
import app from './src/app.js';

dotenv.config({ quiet: true });

const PORT = Number(process.env.PORT) || 3000;

app.listen(PORT, () => {
  console.log(`Servidor escuchando en http://localhost:${PORT}`);
});
