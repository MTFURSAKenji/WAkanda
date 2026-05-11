const express = require('express');
const mysql = require('mysql2/promise');
const bcrypt = require('bcryptjs');
const path = require('path');
const app = express();
const PORT = 3000;

// Database Connection Pool
const pool = mysql.createPool({
    host: 'localhost',
    user: 'root',
    password: '', // Add your MySQL password here
    database: 'fishpond_management'
});

app.use(express.static(__dirname));
app.use(express.json());

// Login API
app.post('/api/login', async (req, res, next) => {
    const { username, password } = req.body;
    try {
        const [users] = await pool.query('SELECT * FROM users WHERE username = ?', [username]);
        if (users.length > 0) {
            const validPassword = await bcrypt.compare(password, users[0].password_hash);
            if (validPassword) return res.json({ success: true, user: { id: users[0].user_id, name: users[0].full_name, role: users[0].role } });
        }
        res.status(401).json({ success: false, message: 'Invalid username or password' });
    } catch (err) { next(err); }
});

// API Endpoints
app.get('/api/fishponds', async (req, res, next) => {
    try {
        const [rows] = await pool.query('SELECT * FROM fishponds');
        res.json(rows);
    } catch (err) { next(err); }
});

app.post('/api/fishponds', async (req, res, next) => {
    const { pond_name, location, size_acres, depth_meters, status, last_maintenance_date, notes } = req.body;
    try {
        const query = 'INSERT INTO fishponds (pond_name, location, size_acres, depth_meters, status, last_maintenance_date, notes) VALUES (?, ?, ?, ?, ?, ?, ?)';
        await pool.query(query, [pond_name, location, size_acres, depth_meters, status, last_maintenance_date || null, notes]);
        res.json({ success: true });
    } catch (err) { next(err); }
});

app.get('/api/lessees', async (req, res, next) => {
    try {
        const [rows] = await pool.query('SELECT * FROM lessees');
        res.json(rows);
    } catch (err) { next(err); }
});

app.get('/api/leases', async (req, res, next) => {
    try {
        const query = `
            SELECT l.*, f.pond_name, les.name as lessee_name 
            FROM leases l
            JOIN fishponds f ON l.pond_id = f.pond_id
            JOIN lessees les ON l.lessee_id = les.lessee_id`;
        const [rows] = await pool.query(query);
        res.json(rows);
    } catch (err) { next(err); }
});

app.post('/api/leases', async (req, res, next) => {
    const { pond_id, lessee_id, start_date, end_date, rent_amount_per_period, payment_frequency } = req.body;
    try {
        const query = 'INSERT INTO leases (pond_id, lessee_id, start_date, end_date, rent_amount_per_period, payment_frequency, status) VALUES (?, ?, ?, ?, ?, ?, "Active")';
        await pool.query(query, [pond_id, lessee_id, start_date, end_date, rent_amount_per_period, payment_frequency]);
        res.json({ success: true });
    } catch (err) { next(err); }
});

app.get('/api/inspections', async (req, res, next) => {
    try {
        const query = `
            SELECT i.*, f.pond_name 
            FROM inspections i
            JOIN fishponds f ON i.pond_id = f.pond_id`;
        const [rows] = await pool.query(query);
        res.json(rows);
    } catch (err) { next(err); }
});

app.post('/api/inspections', async (req, res, next) => {
    const { pond_id, inspection_date, inspector_name, water_quality_notes, pond_condition_notes, recommendations, next_inspection_date } = req.body;
    try {
        const query = 'INSERT INTO inspections (pond_id, inspection_date, inspector_name, water_quality_notes, pond_condition_notes, recommendations, next_inspection_date) VALUES (?, ?, ?, ?, ?, ?, ?)';
        await pool.query(query, [pond_id, inspection_date, inspector_name, water_quality_notes, pond_condition_notes, recommendations, next_inspection_date || null]);
        res.json({ success: true });
    } catch (err) { next(err); }
});

// Centralized Error Handler
app.use((err, req, res, next) => {
    console.error(err.stack);
    res.status(500).json({
        status: 'error',
        message: err.message || 'Internal Server Error'
    });
});

// Serve Main Dashboard
app.get('/', (req, res) => {
    res.sendFile(path.join(__dirname, 'index.html'));
});

app.listen(PORT, () => {
    console.log(`Server running at http://localhost:${PORT}`);
});