require('dotenv').config();

const config = {
  port: Number(process.env.PORT || 8080),
  baseUrl: process.env.BASE_URL || 'http://127.0.0.1:8080',
  jwtAccessSecret:
    process.env.JWT_ACCESS_SECRET || 'smart_gadgets_access_secret',
  jwtRefreshSecret:
    process.env.JWT_REFRESH_SECRET || 'smart_gadgets_refresh_secret',
  mysql: {
    host: process.env.MYSQL_HOST || '127.0.0.1',
    port: Number(process.env.MYSQL_PORT || 3306),
    user: process.env.MYSQL_USER || 'smart_user',
    password: process.env.MYSQL_PASSWORD || 'Smart@123456',
    database: process.env.MYSQL_DATABASE || 'smart_gadgets',
  },
};

module.exports = config;
