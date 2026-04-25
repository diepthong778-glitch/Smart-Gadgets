const ApiError = require('../utils/apiError');

function errorHandler(error, req, res, next) {
  if (res.headersSent) {
    next(error);
    return;
  }

  if (error instanceof ApiError) {
    res.status(error.statusCode).json({ message: error.message });
    return;
  }

  if (error.code === 'ER_DUP_ENTRY') {
    res.status(409).json({ message: 'Dữ liệu đã tồn tại.' });
    return;
  }

  console.error(error);
  res.status(500).json({ message: 'Đã có lỗi xảy ra. Vui lòng thử lại.' });
}

module.exports = errorHandler;
