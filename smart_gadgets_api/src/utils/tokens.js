const crypto = require('crypto');
const jwt = require('jsonwebtoken');
const config = require('../config');

function signAccessToken(user) {
  return jwt.sign(
    {
      sub: user.id,
      email: user.email,
    },
    config.jwtAccessSecret,
    { expiresIn: '2h' },
  );
}

function signRefreshToken(user) {
  return jwt.sign(
    {
      sub: user.id,
      type: 'refresh',
    },
    config.jwtRefreshSecret,
    { expiresIn: '30d' },
  );
}

function hashToken(token) {
  return crypto.createHash('sha256').update(token).digest('hex');
}

function verifyAccessToken(token) {
  return jwt.verify(token, config.jwtAccessSecret);
}

module.exports = {
  signAccessToken,
  signRefreshToken,
  hashToken,
  verifyAccessToken,
};
