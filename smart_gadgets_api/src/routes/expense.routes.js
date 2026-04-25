const { randomUUID } = require('crypto');
const express = require('express');
const path = require('path');
const pool = require('../db/pool');
const auth = require('../middleware/auth');
const upload = require('../middleware/upload');
const ApiError = require('../utils/apiError');
const asyncHandler = require('../utils/asyncHandler');
const { expenseDto, publicFilePath } = require('../utils/formatters');

const router = express.Router();

router.use(auth);

router.get(
  '/',
  asyncHandler(async (req, res) => {
    const query = String(req.query.q || '').trim();
    const category = String(req.query.category || '').trim();
    const params = { userId: req.user.id };
    const conditions = ['user_id = :userId'];

    if (query) {
      params.search = `%${query}%`;
      conditions.push('(title LIKE :search OR note LIKE :search OR category LIKE :search)');
    }

    if (category) {
      params.category = category;
      conditions.push('category = :category');
    }

    const [rows] = await pool.query(
      `SELECT *
       FROM expenses
       WHERE ${conditions.join(' AND ')}
       ORDER BY spent_at DESC, created_at DESC
       LIMIT 100`,
      params,
    );

    res.json(rows.map((row) => toExpenseResponse(row, req)));
  }),
);

router.get(
  '/day',
  asyncHandler(async (req, res) => {
    const date = String(req.query.date || '');
    if (!/^\d{4}-\d{2}-\d{2}$/.test(date)) {
      throw new ApiError(400, 'Ngày không hợp lệ.');
    }

    const [rows] = await pool.query(
      `SELECT *
       FROM expenses
       WHERE user_id = :userId
         AND spent_at >= :startDate
         AND spent_at < DATE_ADD(:startDate, INTERVAL 1 DAY)
       ORDER BY spent_at DESC`,
      {
        userId: req.user.id,
        startDate: date,
      },
    );

    res.json(rows.map((row) => toExpenseResponse(row, req)));
  }),
);

router.get(
  '/month',
  asyncHandler(async (req, res) => {
    const year = Number(req.query.year);
    const month = Number(req.query.month);
    assertMonth(year, month);

    const [rows] = await pool.query(
      `SELECT *
       FROM expenses
       WHERE user_id = :userId
         AND YEAR(spent_at) = :year
         AND MONTH(spent_at) = :month
       ORDER BY spent_at DESC`,
      {
        userId: req.user.id,
        year,
        month,
      },
    );

    res.json(rows.map((row) => toExpenseResponse(row, req)));
  }),
);

router.get(
  '/:id',
  asyncHandler(async (req, res) => {
    const expense = await findExpense(req.user.id, req.params.id);
    res.json(toExpenseResponse(expense, req));
  }),
);

router.post(
  '/',
  upload.single('image'),
  asyncHandler(async (req, res) => {
    const input = readExpenseInput(req);
    const id = randomUUID();
    const imageUrl = req.file ? publicFilePath(path.join('uploads', req.file.filename)) : null;

    await pool.query(
      `INSERT INTO expenses
        (id, user_id, title, amount, category, note, image_url, spent_at)
       VALUES
        (:id, :userId, :title, :amount, :category, :note, :imageUrl, :spentAt)`,
      {
        id,
        userId: req.user.id,
        ...input,
        imageUrl,
      },
    );

    const expense = await findExpense(req.user.id, id);
    res.status(201).json(toExpenseResponse(expense, req));
  }),
);

router.put(
  '/:id',
  upload.single('image'),
  asyncHandler(async (req, res) => {
    await findExpense(req.user.id, req.params.id);
    const input = readExpenseInput(req);
    const imageUrl = req.file ? publicFilePath(path.join('uploads', req.file.filename)) : null;

    await pool.query(
      `UPDATE expenses
       SET title = :title,
           amount = :amount,
           category = :category,
           note = :note,
           spent_at = :spentAt,
           image_url = COALESCE(:imageUrl, image_url)
       WHERE id = :id AND user_id = :userId`,
      {
        id: req.params.id,
        userId: req.user.id,
        ...input,
        imageUrl,
      },
    );

    const expense = await findExpense(req.user.id, req.params.id);
    res.json(toExpenseResponse(expense, req));
  }),
);

router.delete(
  '/:id',
  asyncHandler(async (req, res) => {
    await findExpense(req.user.id, req.params.id);
    await pool.query('DELETE FROM expenses WHERE id = :id AND user_id = :userId', {
      id: req.params.id,
      userId: req.user.id,
    });
    res.json({ ok: true });
  }),
);

async function findExpense(userId, id) {
  const [rows] = await pool.query(
    'SELECT * FROM expenses WHERE id = :id AND user_id = :userId LIMIT 1',
    { id, userId },
  );
  if (!rows[0]) {
    throw new ApiError(404, 'Không tìm thấy khoản chi.');
  }
  return rows[0];
}

function readExpenseInput(req) {
  const title = String(req.body.title || '').trim();
  const amount = Number(req.body.amount);
  const category = String(req.body.category || '').trim();
  const note = String(req.body.note || '').trim() || null;
  const spentAt = new Date(req.body.spentAt || Date.now());

  if (!title || !Number.isInteger(amount) || amount <= 0 || !category || Number.isNaN(spentAt.getTime())) {
    throw new ApiError(400, 'Thông tin chi tiêu không hợp lệ.');
  }

  return {
    title,
    amount,
    category,
    note,
    spentAt: toMysqlDate(spentAt),
  };
}

function toExpenseResponse(row, req) {
  return expenseDto(row, req);
}

function toMysqlDate(date) {
  return date.toISOString().slice(0, 19).replace('T', ' ');
}

function assertMonth(year, month) {
  if (!Number.isInteger(year) || !Number.isInteger(month) || month < 1 || month > 12) {
    throw new ApiError(400, 'Tháng không hợp lệ.');
  }
}

module.exports = router;
