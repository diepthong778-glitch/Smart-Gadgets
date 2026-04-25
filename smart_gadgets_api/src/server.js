const app = require('./app');
const config = require('./config');
const migrate = require('./db/migrate');

async function start() {
  await migrate();

  app.listen(config.port, '0.0.0.0', () => {
    console.log(`Smart Gadgets API listening on http://127.0.0.1:${config.port}`);
  });
}

start().catch((error) => {
  console.error(error);
  process.exit(1);
});
