// The web app itself. It does not open a port here, so the tests can use it too.
const express = require('express');
const os = require('os');

const STUDENT_NAME = 'Muad Aladl';
const STUDENT_ID = '3719';

const app = express();

// Main page: shows the custom message and which pod answered the request
app.get('/', (req, res) => {
  const version = (process.env.APP_VERSION || 'local').slice(0, 7);
  res.send(`<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>CloudScale | ${STUDENT_NAME}</title>
  <style>
    body { margin: 0; min-height: 100vh; display: grid; place-items: center;
           font-family: "Segoe UI", Arial, sans-serif; background: #10243e; color: #fff; }
    main { width: min(560px, 88vw); }
    h1 { font-size: 40px; margin: 0 0 8px; }
    p { color: #c4d3e6; font-size: 18px; margin: 0 0 28px; }
    dl { display: grid; grid-template-columns: auto 1fr; gap: 12px 24px; margin: 0;
         border-top: 1px solid #35506f; padding-top: 24px; }
    dt { color: #8fa9c7; }
    dd { margin: 0; font-family: Consolas, monospace; overflow-wrap: anywhere; }
  </style>
</head>
<body>
  <main>
    <h1>Hello from ${STUDENT_NAME}</h1>
    <p>CloudScale is running on Azure Kubernetes Service.</p>
    <dl>
      <dt>Student ID</dt><dd>${STUDENT_ID}</dd>
      <dt>Served by pod</dt><dd>${os.hostname()}</dd>
      <dt>Version</dt><dd>${version}</dd>
    </dl>
  </main>
</body>
</html>`);
});

// Health endpoint: Kubernetes calls it for the readiness and liveness probes
app.get('/health', (req, res) => {
  res.status(200).json({ status: 'healthy' });
});

module.exports = app;
