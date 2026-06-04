const express = require('express');
const cors = require('cors');
const { Pool } = require('pg');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { v4: uuidv4 } = require('uuid');
require('dotenv').config();

const app = express();
app.use(cors());
app.use(express.json());

const DATABASE_URL = process.env.DATABASE_URL;
const JWT_SECRET = process.env.JWT_SECRET || 'dev-secret-change-me';

if (!DATABASE_URL) {
  console.error('Missing DATABASE_URL env');
  // In serverless, just throw to surface config error
  throw new Error('Missing DATABASE_URL env');
}

const pool = new Pool({ connectionString: DATABASE_URL, ssl: { rejectUnauthorized: false } });

function authMiddleware(req, res, next) {
  const authHeader = req.headers.authorization || '';
  const token = authHeader.startsWith('Bearer ') ? authHeader.slice(7) : null;
  if (!token) return res.status(401).json({ error: 'Unauthorized' });
  try {
    const payload = jwt.verify(token, JWT_SECRET);
    req.user = payload;
    next();
  } catch (e) {
    return res.status(401).json({ error: 'Invalid token' });
  }
}

app.get('/', (req, res) => res.json({ ok: true, service: 'POS Neon API', hint: '/health' }));
app.get('/health', (req, res) => res.json({ ok: true }));

app.post('/auth/register', async (req, res) => {
  try {
    const { name, email, password } = req.body;
    if (!name || !email || !password) return res.status(400).json({ error: 'Missing fields' });

    const { rows: exists } = await pool.query('SELECT id FROM users WHERE email=$1', [email]);
    if (exists.length) return res.status(409).json({ error: 'Email sudah terdaftar' });

    const id = uuidv4();
    const hash = await bcrypt.hash(password, 10);
    const now = new Date().toISOString();

    await pool.query(
      'INSERT INTO users (id, name, email, password, role, created_at, is_active) VALUES ($1,$2,$3,$4,$5,$6,TRUE)',
      [id, name, email, hash, 'admin', now]
    );

    const token = jwt.sign({ sub: id, email }, JWT_SECRET, { expiresIn: '7d' });
    return res.json({ success: true, token, user: { id, name, email, role: 'admin' } });
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Register failed' });
  }
});

// =============== CATEGORIES ==================
app.get('/users/:userId/categories', authMiddleware, async (req, res) => {
  try {
    const { userId } = req.params;
    const { rows } = await pool.query(
      'SELECT * FROM categories WHERE user_id=$1 AND is_active=TRUE ORDER BY name ASC',
      [userId]
    );
    return res.json(rows);
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Failed to load categories' });
  }
});

app.post('/users/:userId/categories', authMiddleware, async (req, res) => {
  try {
    const { userId } = req.params;
    const c = req.body;
    const now = new Date().toISOString();
    const id = c.id || uuidv4();
    await pool.query(
      `INSERT INTO categories (id, user_id, name, description, color, icon, is_active, created_at, updated_at)
       VALUES ($1,$2,$3,$4,$5,$6,TRUE,$7,$8)
       ON CONFLICT (id) DO UPDATE SET 
         name=EXCLUDED.name, description=EXCLUDED.description, color=EXCLUDED.color, icon=EXCLUDED.icon,
         is_active=EXCLUDED.is_active, updated_at=EXCLUDED.updated_at`,
      [id, userId, c.name, c.description || null, c.color || null, c.icon || null, c.created_at || now, c.updated_at || now]
    );
    return res.json({ success: true, id });
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Failed to save category' });
  }
});

app.patch('/users/:userId/categories/:id', authMiddleware, async (req, res) => {
  try {
    const { userId, id } = req.params;
    const c = req.body;
    const now = new Date().toISOString();
    await pool.query(
      `UPDATE categories SET name=$1, description=$2, color=$3, icon=$4, updated_at=$5
       WHERE id=$6 AND user_id=$7`,
      [c.name, c.description || null, c.color || null, c.icon || null, now, id, userId]
    );
    return res.json({ success: true });
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Failed to update category' });
  }
});

app.delete('/users/:userId/categories/:id', authMiddleware, async (req, res) => {
  try {
    const { userId, id } = req.params;
    await pool.query(
      'UPDATE categories SET is_active=FALSE, updated_at=$1 WHERE id=$2 AND user_id=$3',
      [new Date().toISOString(), id, userId]
    );
    return res.json({ success: true });
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Failed to delete category' });
  }
});

// =============== INGREDIENTS ==================
app.get('/users/:userId/ingredients', authMiddleware, async (req, res) => {
  try {
    const { userId } = req.params;
    const { rows } = await pool.query(
      'SELECT * FROM ingredients WHERE user_id=$1 AND is_active=TRUE ORDER BY name ASC',
      [userId]
    );
    return res.json(rows);
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Failed to load ingredients' });
  }
});

app.post('/users/:userId/ingredients', authMiddleware, async (req, res) => {
  try {
    const { userId } = req.params;
    const ing = req.body;
    const now = new Date().toISOString();
    const id = ing.id || uuidv4();
    await pool.query(
      `INSERT INTO ingredients (id, user_id, name, stock, min_stock, is_active, created_at, updated_at)
       VALUES ($1,$2,$3,$4,$5,TRUE,$6,$7)
       ON CONFLICT (id) DO UPDATE SET 
         name=EXCLUDED.name, stock=EXCLUDED.stock, min_stock=EXCLUDED.min_stock,
         is_active=EXCLUDED.is_active, updated_at=EXCLUDED.updated_at`,
      [id, userId, ing.name, ing.stock ?? 0, ing.min_stock ?? 0, ing.created_at || now, ing.updated_at || now]
    );
    return res.json({ success: true, id });
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Failed to save ingredient' });
  }
});

app.patch('/users/:userId/ingredients/:id', authMiddleware, async (req, res) => {
  try {
    const { userId, id } = req.params;
    const ing = req.body;
    const now = new Date().toISOString();
    await pool.query(
      `UPDATE ingredients SET name=$1, stock=$2, min_stock=$3, updated_at=$4
       WHERE id=$5 AND user_id=$6`,
      [ing.name, ing.stock ?? 0, ing.min_stock ?? 0, now, id, userId]
    );
    return res.json({ success: true });
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Failed to update ingredient' });
  }
});

app.delete('/users/:userId/ingredients/:id', authMiddleware, async (req, res) => {
  try {
    const { userId, id } = req.params;
    await pool.query(
      'UPDATE ingredients SET is_active=FALSE, updated_at=$1 WHERE id=$2 AND user_id=$3',
      [new Date().toISOString(), id, userId]
    );
    return res.json({ success: true });
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Failed to delete ingredient' });
  }
});

// =============== INVENTORY ACTIVITIES ==================
app.get('/users/:userId/activities', authMiddleware, async (req, res) => {
  try {
    const { userId } = req.params;
    const { rows } = await pool.query(
      'SELECT * FROM inventory_activities WHERE user_id=$1 ORDER BY created_at DESC',
      [userId]
    );
    return res.json(rows);
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Failed to load activities' });
  }
});

app.post('/users/:userId/activities', authMiddleware, async (req, res) => {
  try {
    const { userId } = req.params;
    const a = req.body;
    const id = a.id || uuidv4();
    await pool.query(
      `INSERT INTO inventory_activities (id, user_id, ingredient_id, ingredient_name, activity_type, quantity_before, quantity_after, quantity_changed, created_at, notes, reason, responsible_person)
       VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12)`,
      [id, userId, a.ingredient_id, a.ingredient_name, a.activity_type, a.quantity_before, a.quantity_after, a.quantity_changed, a.created_at, a.notes || null, a.reason || null, a.responsible_person || null]
    );
    return res.json({ success: true, id });
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Failed to add activity' });
  }
});

// =============== TRANSACTIONS ==================
app.get('/users/:userId/transactions', authMiddleware, async (req, res) => {
  try {
    const { userId } = req.params;
    const { status } = req.query;
    let sql = 'SELECT * FROM transactions WHERE user_id=$1';
    const args = [userId];
    if (status) { sql += ' AND status=$2'; args.push(status); }
    sql += ' ORDER BY created_at DESC LIMIT 200';
    const { rows } = await pool.query(sql, args);
    return res.json(rows);
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Failed to load transactions' });
  }
});

app.post('/users/:userId/transactions', authMiddleware, async (req, res) => {
  const client = await pool.connect();
  try {
    const { userId } = req.params;
    const t = req.body;
    const now = new Date().toISOString();
    const id = t.id || uuidv4();
    await client.query('BEGIN');
    await client.query(
      `INSERT INTO transactions (id, user_id, subtotal, tax, discount, total, payment_method, status, created_at, notes, customer_name, customer_phone)
       VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12)`,
      [id, userId, t.subtotal, t.tax, t.discount ?? 0, t.total, t.payment_method, t.status || 'completed', t.created_at || now, t.notes || null, t.customer_name || null, t.customer_phone || null]
    );
    const items = Array.isArray(t.items) ? t.items : [];
    for (const it of items) {
      await client.query(
        `INSERT INTO transaction_items (transaction_id, product_id, product_name, price, quantity, total, notes)
         VALUES ($1,$2,$3,$4,$5,$6,$7)`,
        [id, it.product_id, it.product_name, it.price, it.quantity, it.total, it.notes || null]
      );
    }
    await client.query('COMMIT');
    return res.json({ success: true, id });
  } catch (e) {
    await pool.query('ROLLBACK');
    console.error(e);
    return res.status(500).json({ error: 'Failed to save transaction' });
  } finally {
    client.release();
  }
});

app.delete('/users/:userId/transactions/:id', authMiddleware, async (req, res) => {
  const client = await pool.connect();
  try {
    const { userId, id } = req.params;
    await client.query('BEGIN');
    await client.query('DELETE FROM transaction_items WHERE transaction_id=$1', [id]);
    await client.query('DELETE FROM transactions WHERE id=$1 AND user_id=$2', [id, userId]);
    await client.query('COMMIT');
    return res.json({ success: true });
  } catch (e) {
    await client.query('ROLLBACK');
    console.error(e);
    return res.status(500).json({ error: 'Failed to delete transaction' });
  } finally {
    client.release();
  }
});

// =============== SETTINGS ==================
app.get('/settings', async (req, res) => {
  try {
    const { rows } = await pool.query('SELECT * FROM settings ORDER BY id DESC LIMIT 1');
    if (!rows.length) {
      const now = new Date().toISOString();
      await pool.query(
        `INSERT INTO settings (tax_rate, include_tax_in_price, tax_label, business_name, updated_at)
         VALUES (0.1, FALSE, 'Pajak & Service', 'POS Mobile App', $1)`,
        [now]
      );
      const { rows: r2 } = await pool.query('SELECT * FROM settings ORDER BY id DESC LIMIT 1');
      return res.json(r2[0]);
    }
    return res.json(rows[0]);
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Failed to load settings' });
  }
});

app.put('/settings', authMiddleware, async (req, res) => {
  try {
    const s = req.body;
    const now = new Date().toISOString();
    await pool.query(
      `UPDATE settings SET tax_rate=$1, include_tax_in_price=$2, tax_label=$3, business_name=$4, business_address=$5, business_phone=$6, updated_at=$7 WHERE id=(SELECT id FROM settings ORDER BY id DESC LIMIT 1)`,
      [s.tax_rate ?? 0.1, !!s.include_tax_in_price, s.tax_label || 'Pajak & Service', s.business_name || 'POS Mobile App', s.business_address || null, s.business_phone || null, now]
    );
    const { rows } = await pool.query('SELECT * FROM settings ORDER BY id DESC LIMIT 1');
    return res.json(rows[0]);
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Failed to update settings' });
  }
});

// =============== PRODUCTS & AUTH LOGIN (kept) ==================
app.post('/auth/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    const { rows } = await pool.query('SELECT id, name, email, password, role FROM users WHERE email=$1 AND is_active=TRUE', [email]);
    if (!rows.length) return res.status(401).json({ error: 'Email tidak terdaftar' });
    const user = rows[0];
    const ok = await bcrypt.compare(password, user.password);
    if (!ok) return res.status(401).json({ error: 'Password salah' });

    const token = jwt.sign({ sub: user.id, email: user.email }, JWT_SECRET, { expiresIn: '7d' });
    await pool.query('UPDATE users SET last_login=$1 WHERE id=$2', [new Date().toISOString(), user.id]);

    return res.json({ success: true, token, user: { id: user.id, name: user.name, email: user.email, role: user.role } });
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Login failed' });
  }
});

app.get('/users/:userId/products', authMiddleware, async (req, res) => {
  try {
    const { userId } = req.params;
    const { rows } = await pool.query(
      'SELECT * FROM products WHERE user_id=$1 AND is_active=TRUE ORDER BY name ASC',
      [userId]
    );
    return res.json(rows);
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Failed to load products' });
  }
});

app.post('/users/:userId/products', authMiddleware, async (req, res) => {
  try {
    const { userId } = req.params;
    const p = req.body;
    const now = new Date().toISOString();
    const id = p.id || uuidv4();

    await pool.query(
      `INSERT INTO products (id, user_id, name, description, price, sku, barcode, category, image_url, is_active, created_at, updated_at)
       VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,TRUE,$10,$11)
       ON CONFLICT (id) DO UPDATE SET 
         name=EXCLUDED.name, description=EXCLUDED.description, price=EXCLUDED.price, sku=EXCLUDED.sku,
         barcode=EXCLUDED.barcode, category=EXCLUDED.category, image_url=EXCLUDED.image_url,
         is_active=EXCLUDED.is_active, updated_at=EXCLUDED.updated_at`,
      [id, userId, p.name, p.description || null, p.price, p.sku || null, p.barcode || null, p.category || null, p.image_url || null, p.created_at || now, p.updated_at || now]
    );

    return res.json({ success: true, id });
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Failed to save product' });
  }
});

app.patch('/users/:userId/products/:id', authMiddleware, async (req, res) => {
  try {
    const { userId, id } = req.params;
    const p = req.body;
    const now = new Date().toISOString();
    await pool.query(
      `UPDATE products SET name=$1, description=$2, price=$3, sku=$4, barcode=$5, category=$6, image_url=$7, updated_at=$8
       WHERE id=$9 AND user_id=$10`,
      [p.name, p.description || null, p.price, p.sku || null, p.barcode || null, p.category || null, p.image_url || null, now, id, userId]
    );
    return res.json({ success: true });
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Failed to update product' });
  }
});

app.delete('/users/:userId/products/:id', authMiddleware, async (req, res) => {
  try {
    const { userId, id } = req.params;
    await pool.query(
      'UPDATE products SET is_active=FALSE, updated_at=$1 WHERE id=$2 AND user_id=$3',
      [new Date().toISOString(), id, userId]
    );
    return res.json({ success: true });
  } catch (e) {
    console.error(e);
    return res.status(500).json({ error: 'Failed to delete product' });
  }
});

module.exports = { app };
