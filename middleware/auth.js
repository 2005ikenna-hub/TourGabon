const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET || 'tourgabon-local-development';

function signToken(user) {
  return jwt.sign(
    {
      id: user.id_utilisateur,
      nom: user.nom,
      email: user.email,
      type: user.type,
    },
    JWT_SECRET,
    { expiresIn: '7d' },
  );
}

function requireAuth(req, res, next) {
  const authorization = req.headers.authorization || '';
  const token = authorization.startsWith('Bearer ')
    ? authorization.slice(7)
    : '';

  if (!token) {
    return res
      .status(401)
      .json({ success: false, message: 'Authentification requise' });
  }

  try {
    req.user = jwt.verify(token, JWT_SECRET);
    return next();
  } catch {
    return res
      .status(401)
      .json({ success: false, message: 'Jeton invalide ou expiré' });
  }
}

function requireType(...types) {
  return (req, res, next) => {
    if (!req.user || !types.includes(req.user.type)) {
      return res.status(403).json({ success: false, message: 'Accès refusé' });
    }
    return next();
  };
}

module.exports = { signToken, requireAuth, requireType };
