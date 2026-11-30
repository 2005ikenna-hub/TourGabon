const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET;
if (!JWT_SECRET) {
  console.warn('⚠️  JWT_SECRET absent du fichier .env : une valeur de développement est utilisée.');
}
const secret = () => JWT_SECRET || 'dev_only_tour_gabon_secret';

exports.signToken = (user) =>
  jwt.sign({ id: user.id_utilisateur, email: user.email, type: user.type }, secret(), { expiresIn: '24h' });

exports.requireAuth = (req, res, next) => {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  if (!token) return res.status(401).json({ success: false, message: 'Authentification requise' });
  try {
    req.user = jwt.verify(token, secret());
    next();
  } catch {
    res.status(401).json({ success: false, message: 'Jeton invalide ou expiré' });
  }
};

exports.requireType = (...types) => (req, res, next) =>
  types.includes(req.user?.type)
    ? next()
    : res.status(403).json({ success: false, message: 'Droits insuffisants' });
