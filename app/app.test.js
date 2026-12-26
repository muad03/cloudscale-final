const test = require('node:test');
const assert = require('node:assert');
const app = require('./app');

let server;
let url;

test.before(async () => {
  server = app.listen(0); // 0 = any free port
  await new Promise((resolve) => server.once('listening', resolve));
  url = `http://localhost:${server.address().port}`;
});

test.after(() => server.close());

test('/health returns 200 and healthy', async () => {
  const res = await fetch(`${url}/health`);
  assert.strictEqual(res.status, 200);
  assert.deepStrictEqual(await res.json(), { status: 'healthy' });
});

test('the main page shows the student name', async () => {
  const res = await fetch(url);
  assert.strictEqual(res.status, 200);
  assert.match(await res.text(), /Hello from Muad Aladl/);
});
