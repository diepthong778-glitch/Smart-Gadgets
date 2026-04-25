const { randomUUID } = require('crypto');
const express = require('express');
const pool = require('../db/pool');
const auth = require('../middleware/auth');
const ApiError = require('../utils/apiError');
const asyncHandler = require('../utils/asyncHandler');

const router = express.Router();

router.use(auth);

router.get(
  '/month',
  asyncHandler(async (req, res) => {
    const year = Number(req.query.year);
    const month = Number(req.query.month);
    assertMonth(year, month);

    const budget = await getBudget(req.user.id, year, month);
    const spent = await getSpent(req.user.id, year, month);

    res.json({
      year,
      month,
      amount: budget?.amount || 0,
      spent,
    });
  }),
);

router.put(
  '/month',
  asyncHandler(async (req, res) => {
    const year = Number(req.body.year);
    const month = Number(req.body.month);
    const amount = Number(req.body.amount);
    assertMonth(year, month);

    if (!Number.isInteger(amount) || amount < 0) {
      throw new ApiError(400, 'Ngân sách không hợp lệ.');
    }

    const existing = await getBudget(req.user.id, year, month);
    if (existing) {
      await pool.query(
        `UPDATE monthly_budgets
         SET amount = :amount
         WHERE user_id = :userId AND year = :year AND month = :month`,
        {
          userId: req.user.id,
          year,
          month,
          amount,
        },
      );
    } else {
      await pool.query(
        `INSERT INTO monthly_budgets (id, user_id, year, month, amount)
         VALUES (:id, :userId, :year, :month, :amount)`,
        {
          id: randomUUID(),
          userId: req.user.id,
          year,
          month,
          amount,
        },
      );
    }

    const spent = await getSpent(req.user.id, year, month);
    res.json({ year, month, amount, spent });
  }),
);

async function getBudget(userId, year, month) {
  const [rows] = await pool.query(
    `SELECT *
     FROM monthly_budgets
     WHERE user_id = :userId AND year = :year AND month = :month
     LIMIT 1`,
    { userId, year, month },
  );
  return rows[0] || null;
}

async function getSpent(userId, year, month) {
  const [rows] = await pool.query(
    `SELECT COALESCE(SUM(amount), 0) AS total
     FROM expenses
     WHERE user_id = :userId
       AND YEAR(spent_at) = :year
       AND MONTH(spent_at) = :month`,
    { userId, year, month },
  );
  return Number(rows[0]?.total || 0);
}

function assertMonth(year, month) {
  if (!Number.isInteger(year) || !Number.isInteger(month) || month < 1 || month > 12) {
    throw new ApiError(400, 'Tháng không hợp lệ.');
  }
}

module.exports = router;
