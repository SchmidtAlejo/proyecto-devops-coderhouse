const request = require('supertest');
const { createApp } = require('../src/app');

describe('devops-pf-api', () => {
  let app;

  beforeEach(() => {
    app = createApp();
  });

  test('GET / returns service info', async () => {
    const res = await request(app).get('/');
    expect(res.status).toBe(200);
    expect(res.body.service).toBe('devops-pf-api');
  });

  test('GET /health returns ok', async () => {
    const res = await request(app).get('/health');
    expect(res.status).toBe(200);
    expect(res.body.status).toBe('ok');
  });

  test('GET /ready returns ready', async () => {
    const res = await request(app).get('/ready');
    expect(res.status).toBe(200);
    expect(res.body.status).toBe('ready');
  });

  test('GET /ready returns 503 when not ready', async () => {
    app.setReady(false);
    const res = await request(app).get('/ready');
    expect(res.status).toBe(503);
  });

  test('GET /metrics exposes Prometheus format', async () => {
    const res = await request(app).get('/metrics');
    expect(res.status).toBe(200);
    expect(res.text).toMatch(/http_requests_total/);
  });

  test('GET /api/items lists items', async () => {
    const res = await request(app).get('/api/items');
    expect(res.status).toBe(200);
    expect(Array.isArray(res.body.items)).toBe(true);
    expect(res.body.items.length).toBeGreaterThanOrEqual(2);
  });

  test('GET /api/items/:id returns item', async () => {
    const res = await request(app).get('/api/items/1');
    expect(res.status).toBe(200);
    expect(res.body.id).toBe(1);
  });

  test('GET /api/items/:id returns 404 for unknown id', async () => {
    const res = await request(app).get('/api/items/9999');
    expect(res.status).toBe(404);
  });

  test('POST /api/items creates item', async () => {
    const res = await request(app)
      .post('/api/items')
      .send({ name: 'New', price: 5.5 });
    expect(res.status).toBe(201);
    expect(res.body.name).toBe('New');
  });

  test('POST /api/items validates payload', async () => {
    const res = await request(app).post('/api/items').send({ name: 'x' });
    expect(res.status).toBe(400);
  });
});