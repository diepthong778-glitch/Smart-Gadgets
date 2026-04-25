const express = require('express');
const pool = require('../db/pool');
const auth = require('../middleware/auth');
const ApiError = require('../utils/apiError');
const asyncHandler = require('../utils/asyncHandler');

const router = express.Router();

router.use(auth);

router.get(
  '/summary',
  asyncHandler(async (req, res) => {
    const year = Number(req.query.year);
    const month = Number(req.query.month);
    assertMonth(year, month);

    const today = new Date();
    const todayDate = today.toISOString().slice(0, 10);
    const weekStart = startOfWeek(today).toISOString().slice(0, 10);
    const monthTotal = await totalForMonth(req.user.id, year, month);
    const todayTotal = await totalBetween(
      req.user.id,
      todayDate,
      addDays(todayDate, 1),
    );
    const weekTotal = await totalBetween(
      req.user.id,
      weekStart,
      addDays(weekStart, 7),
    );
    const monthlyBudget = await budgetAmount(req.user.id, year, month);

    res.json({
      todayTotal,
      weekTotal,
      monthTotal,
      monthlyBudget,
    });
  }),
);

router.get(
  '/categories',
  asyncHandler(async (req, res) => {
    const year = Number(req.query.year);
    const month = Number(req.query.month);
    assertMonth(year, month);

    const [rows] = await pool.query(
      `SELECT category, COALESCE(SUM(amount), 0) AS amount
       FROM expenses
       WHERE user_id = :userId
         AND YEAR(spent_at) = :year
         AND MONTH(spent_at) = :month
       GROUP BY category
       ORDER BY amount DESC`,
      {
        userId: req.user.id,
        year,
        month,
      },
    );

    const total = rows.reduce((sum, row) => sum + Number(row.amount), 0);
    res.json(
      rows.map((row) => ({
        category: row.category,
        amount: Number(row.amount),
        percent: total <= 0 ? 0 : Number(row.amount) / total,
      })),
    );
  }),
);

router.get(
  '/daily',
  asyncHandler(async (req, res) => {
    const start = String(req.query.start || '');
    const end = String(req.query.end || '');
    if (!isDate(start) || !isDate(end)) {
      throw new ApiError(400, 'Khoảng ngày không hợp lệ.');
    }

    const [rows] = await pool.query(
      `SELECT DATE(spent_at) AS date, COALESCE(SUM(amount), 0) AS amount
       FROM expenses
       WHERE user_id = :userId
         AND spent_at >= :start
         AND spent_at < :end
       GROUP BY DATE(spent_at)
       ORDER BY date ASC`,
      {
        userId: req.user.id,
        start,
        end,
      },
    );

    res.json(
      rows.map((row) => ({
        date: toDateOnly(row.date),
        amount: Number(row.amount),
      })),
    );
  }),
);

async function totalForMonth(userId, year, month) {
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

async function totalBetween(userId, start, end) {
  const [rows] = await pool.query(
    `SELECT COALESCE(SUM(amount), 0) AS total
     FROM expenses
     WHERE user_id = :userId
       AND spent_at >= :start
       AND spent_at < :end`,
    { userId, start, end },
  );
  return Number(rows[0]?.total || 0);
}

async function budgetAmount(userId, year, month) {
  const [rows] = await pool.query(
    `SELECT amount
     FROM monthly_budgets
     WHERE user_id = :userId AND year = :year AND month = :month
     LIMIT 1`,
    { userId, year, month },
  );
  return Number(rows[0]?.amount || 0);
}

function assertMonth(year, month) {
  if (!Number.isInteger(year) || !Number.isInteger(month) || month < 1 || month > 12) {
    throw new ApiError(400, 'Tháng không hợp lệ.');
  }
}

function isDate(value) {
  return /^\d{4}-\d{2}-\d{2}$/.test(value);
}

function startOfWeek(date) {
  const result = new Date(Date.UTC(date.getUTCFullYear(), date.getUTCMonth(), date.getUTCDate()));
  const day = result.getUTCDay() || 7;
  result.setUTCDate(result.getUTCDate() - day + 1);
  return result;
}

function addDays(dateText, days) {
  const date = new Date(`${dateText}T00:00:00.000Z`);
  date.setUTCDate(date.getUTCDate() + days);
  return date.toISOString().slice(0, 10);
}

function toDateOnly(value) {
  return new Date(value).toISOString().slice(0, 10);
}

module.exports = router;
