// Charge database/schema_et_donnees.sql (ou donnees.sql avec --donnees) dans XMLForge.
// Usage : npm run seed            (crée les tables puis insère les données, base vide requise)
//         npm run seed -- --donnees   (insère seulement les données, tables déjà créées)
require('dotenv').config();
const fs = require('fs');
const path = require('path');
const db = require('../config/xmlforge');

const fichier = process.argv.includes('--donnees') ? 'donnees.sql' : 'schema_et_donnees.sql';
const sql = fs.readFileSync(path.join(__dirname, '..', 'database', fichier), 'utf8');

// chaque instruction se termine par ";" en fin de ligne (les ";" dans le texte ne sont pas en fin de ligne)
const instructions = sql.split(/;\s*\n/).map((s) => s.trim()).filter(Boolean);

(async () => {
  try {
    for (const [i, ins] of instructions.entries()) {
      await db.query(ins);
      console.log(`✔ ${i + 1}/${instructions.length} : ${ins.slice(0, 50).replace(/\s+/g, ' ')}…`);
    }
    console.log('Base tourGabon_db chargée.');
  } catch (e) {
    console.error('✖ Échec :', e.message, e.errorCode || '');
    process.exitCode = 1;
  } finally {
    db.close();
  }
})();
