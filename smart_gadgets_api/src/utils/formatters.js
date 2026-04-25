function userDto(row) {
  return {
    id: row.id,
    fullName: row.full_name,
    email: row.email,
    avatarUrl: row.avatar_url,
  };
}

function expenseDto(row, req) {
  return {
    id: row.id,
    title: row.title,
    amount: Number(row.amount),
    category: row.category,
    note: row.note,
    imageUrl: fileUrl(row.image_url, req),
    spentAt: toIso(row.spent_at),
    createdAt: toIso(row.created_at),
    updatedAt: toIso(row.updated_at),
  };
}

function publicFilePath(path) {
  if (!path) {
    return null;
  }
  return path.replace(/\\/g, '/');
}

function fileUrl(path, req) {
  if (!path) {
    return null;
  }

  if (path.startsWith('http://') || path.startsWith('https://')) {
    return path;
  }

  if (!req) {
    return path;
  }

  const host = req.get('host');
  return `${req.protocol}://${host}/${path.replace(/^\/+/, '')}`;
}

function toIso(value) {
  if (!value) {
    return null;
  }
  return new Date(value).toISOString();
}

module.exports = {
  userDto,
  expenseDto,
  publicFilePath,
};
