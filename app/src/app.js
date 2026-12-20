const express = require('express');
const client = require('prom-client');

const register = new client.Registry();
client.collectDefaultMetrics({ register });

const httpRequestsTotal = new client.Counter({
  name: 'http_requests_total',
  help: 'Total HTTP requests',
  labelNames: ['method', 'route', 'status_code'],
  registers: [register],
});

const httpRequestDurationSeconds = new client.Histogram({
  name: 'http_request_duration_seconds',
  help: 'HTTP request latency in seconds',
  labelNames: ['method', 'route', 'status_code'],
  buckets: [0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1, 2.5],
  registers: [register],
});

let ready = true;

const items = [
  { id: 1, name: 'Widget', price: 9.99 },
  { id: 2, name: 'Gadget', price: 19.99 },
];

function createApp() {
  const app = express();
  app.use(express.json());

  app.use((req, res, next) => {
    const start = process.hrtime.bigint();
    res.on('finish', () => {
      const route = req.route?.path || req.path || 'unknown';
      const labels = {
        method: req.method,
        route,
        status_code: String(res.statusCode),
      };
      httpRequestsTotal.inc(labels);
      const durationNs = Number(process.hrtime.bigint() - start);
      httpRequestDurationSeconds.observe(labels, durationNs / 1e9);
    });
    next();
  });

  app.get('/', (_req, res) => {
    res.json({
      service: 'devops-pf-api',
      version: process.env.APP_VERSION || '1.0.0',
    });
  });

  app.get('/health', (_req, res) => {
    res.json({ status: 'ok' });
  });

  app.get('/ready', (_req, res) => {
    if (!ready) {
      return res.status(503).json({ status: 'not_ready' });
    }
    return res.json({ status: 'ready' });
  });

  app.get('/metrics', async (_req, res) => {
    res.set('Content-Type', register.contentType);
    res.end(await register.metrics());
  });

  app.get('/api/items', (_req, res) => {
    res.json({ items });
  });

  app.get('/api/items/:id', (req, res) => {
    const id = Number(req.params.id);
    const item = items.find((i) => i.id === id);
    if (!item) {
      return res.status(404).json({ error: 'not_found' });
    }
    return res.json(item);
  });

  app.post('/api/items', (req, res) => {
    const { name, price } = req.body || {};
    if (!name || typeof price !== 'number') {
      return res.status(400).json({ error: 'invalid_payload' });
    }
    const item = { id: items.length + 1, name, price };
    items.push(item);
    return res.status(201).json(item);
  });

  app.setReady = (value) => {
    ready = Boolean(value);
  };

  return app;
}

module.exports = { createApp, register };