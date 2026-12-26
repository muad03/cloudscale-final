// Starts the web app
const app = require('./app');

const PORT = process.env.PORT || 3000;

const server = app.listen(PORT, () => {
  console.log(`CloudScale app listening on port ${PORT}`);
});

// Kubernetes sends SIGTERM before it stops a pod. Finish open requests, then exit.
process.on('SIGTERM', () => {
  server.close(() => process.exit(0));
  server.closeIdleConnections();
});
