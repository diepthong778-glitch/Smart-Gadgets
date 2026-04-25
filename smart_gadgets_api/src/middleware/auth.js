const pool = require('../db/pool');
const ApiError = require('../utils/apiError');
const { verifyAccessToken } = require('../utils/tokens');

async function auth(req, res, next) {
  try {
    const header = req.headers.authorization || '';
    const [scheme, token] = header.split(' ');

    if (scheme !== 'Bearer' || !token) {
      throw new ApiError(401, 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.');
    }

    const payload = verifyAccessToken(token);
    const [rows] = await pool.query(
      'SELECT id, full_name, email, avatar_url FROM users WHERE id = :id LIMIT 1',
      { id: payload.sub },
    );

    if (!rows[0]) {
      throw new ApiError(401, 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.');
    }

    req.user = rows[0];
    next();
  } catch (error) {
    if (error instanceof ApiError) {
      next(error);
      return;
    }

    next(new ApiError(401, 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.'));
  }
}

module.exports = auth;
