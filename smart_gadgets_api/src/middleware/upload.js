const fs = require('fs');
const path = require('path');
const multer = require('multer');
const ApiError = require('../utils/apiError');

const uploadRoot = path.join(__dirname, '..', '..', 'uploads');
fs.mkdirSync(uploadRoot, { recursive: true });

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadRoot);
  },
  filename: (req, file, cb) => {
    const ext = path.extname(file.originalname || '').toLowerCase() || '.jpg';
    cb(null, `${Date.now()}-${cryptoSafeName(file.fieldname)}${ext}`);
  },
});

function cryptoSafeName(value) {
  return String(value || 'image').replace(/[^a-z0-9-_]/gi, '').toLowerCase();
}

const upload = multer({
  storage,
  limits: {
    fileSize: 8 * 1024 * 1024,
  },
  fileFilter: (req, file, cb) => {
    if (!file.mimetype.startsWith('image/')) {
      cb(new ApiError(400, 'Ảnh tải lên không hợp lệ.'));
      return;
    }

    cb(null, true);
  },
});

module.exports = upload;
