const express = require('express');
const auth = require('../middleware/auth');
const { userDto } = require('../utils/formatters');

const router = express.Router();

router.get('/me', auth, (req, res) => {
  res.json(userDto(req.user));
});

module.exports = router;
