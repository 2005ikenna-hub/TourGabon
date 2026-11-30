require('dotenv').config();
const express = require('express');
const cors = require('cors');

const siteRoutes = require('./routes/siteRoutes');
const authRoutes = require('./routes/authRoutes');
const avisRoutes = require('./routes/avisRoutes');
const evenementRoutes = require('./routes/evenementRoutes');
const userRoutes = require('./routes/userRoutes');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

app.use('/api/sites', siteRoutes);
app.use('/api/auth', authRoutes);
app.use('/api/users', userRoutes);
app.use('/api/avis', avisRoutes);
app.use('/api/evenements', evenementRoutes);

app.get('/', (req, res) => {
  res.send("API TourGabon en cours d'exécution...");
});

app.get('/api/health', async (req, res) => {
  const xmlforge = require('./config/xmlforge');
  const credentialsConfigured = Boolean(
    process.env.XMLFORGE_USER && process.env.XMLFORGE_PASSWORD,
  );
  const databaseId =
    process.env.XMLFORGE_DATABASE_ID || process.env.XMLFORGE_DATABASE || '';
  const tcpReachable = await xmlforge.isTcpReachable();
  let databaseAuthenticated = false;
  let databaseError = null;

  if (tcpReachable && credentialsConfigured && databaseId) {
    try {
      await xmlforge.query('SELECT 1 AS health_check');
      databaseAuthenticated = true;
    } catch (error) {
      databaseError = error.message;
    }
  }

  res.status(200).json({
    success: true,
    api: 'ok',
    xmlforge: {
      host: process.env.XMLFORGE_HOST || '127.0.0.1',
      port: Number(process.env.XMLFORGE_PORT || 3307),
      databaseId: databaseId || null,
      tcpReachable,
      credentialsConfigured,
      databaseConfigured: Boolean(databaseId),
      databaseAuthenticated,
      ready: databaseAuthenticated,
      error: databaseError,
    },
  });
});

app.listen(PORT, () => {
  console.log(`Serveur démarré sur http://localhost:${PORT}`);
});
