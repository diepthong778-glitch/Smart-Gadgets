const bcrypt = require('bcryptjs');
const { randomUUID } = require('crypto');
const express = require('express');
const pool = require('../db/pool');
const auth = require('../middleware/auth');
const ApiError = require('../utils/apiError');
const asyncHandler = require('../utils/asyncHandler');
const { userDto } = require('../utils/formatters');
const {
  hashToken,
  signAccessToken,
  signRefreshToken,
} = require('../utils/tokens');

const router = express.Router();

router.post(
  '/register',
  asyncHandler(async (req, res) => {
    const fullName = String(req.body.fullName || '').trim();
    const email = String(req.body.email || '').trim().toLowerCase();
    const password = String(req.body.password || '');

    if (!fullName || !email || password.length < 6) {
      throw new ApiError(400, 'Thông tin đăng ký không hợp lệ.');
    }

    const [existing] = await pool.query(
      'SELECT id FROM users WHERE email = :email LIMIT 1',
      { email },
    );
    if (existing[0]) {
      throw new ApiError(409, 'Email này đã được đăng ký.');
    }

    const id = randomUUID();
    const passwordHash = await bcrypt.hash(password, 12);

    await pool.query(
      `INSERT INTO users (id, full_name, email, password_hash)
       VALUES (:id, :fullName, :email, :passwordHash)`,
      { id, fullName, email, passwordHash },
    );

    const user = { id, full_name: fullName, email, avatar_url: null };
    const payload = await createAuthPayload(user);
    res.status(201).json(payload);
  }),
);

router.post(
  '/login',
  asyncHandler(async (req, res) => {
    const email = String(req.body.email || '').trim().toLowerCase();
    const password = String(req.body.password || '');

    const [rows] = await pool.query(
      `SELECT id, full_name, email, avatar_url, password_hash
       FROM users
       WHERE email = :email
       LIMIT 1`,
      { email },
    );
    const user = rows[0];

    if (!user || !(await bcrypt.compare(password, user.password_hash))) {
      throw new ApiError(401, 'Đăng nhập thất bại.');
    }

    const payload = await createAuthPayload(user);
    res.json(payload);
  }),
);

router.get('/me', auth, (req, res) => {
  res.json(userDto(req.user));
});

router.post(
  '/logout',
  auth,
  asyncHandler(async (req, res) => {
    await pool.query('DELETE FROM refresh_tokens WHERE user_id = :userId', {
      userId: req.user.id,
    });
    res.json({ ok: true });
  }),
);

async function createAuthPayload(user) {
  const accessToken = signAccessToken({
    id: user.id,
    email: user.email,
  });
  const refreshToken = signRefreshToken({ id: user.id });

  await pool.query(
    `INSERT INTO refresh_tokens (id, user_id, token_hash, expires_at)
     VALUES (:id, :userId, :tokenHash, DATE_ADD(UTC_TIMESTAMP(), INTERVAL 30 DAY))`,
    {
      id: randomUUID(),
      userId: user.id,
      tokenHash: hashToken(refreshToken),
    },
  );

  return {
    accessToken,
    refreshToken,
    user: userDto(user),
  };
}

module.exports = router;
