const mysql = require('mysql2/promise');
const bcrypt = require('bcryptjs');

async function createAdmin() {
    const connection = await mysql.createConnection({
        host: 'localhost',
        user: 'root',
        password: '', // Update if your MySQL has a password
        database: 'fishpond_management'
    });

    const username = 'admin';
    const password = 'admin123';
    const hashedPassword = await bcrypt.hash(password, 10);

    try {
        await connection.execute(
            'INSERT INTO users (username, password_hash, full_name, role) VALUES (?, ?, ?, ?)',
            [username, hashedPassword, 'System Administrator', 'Admin']
        );
        console.log('Admin user created successfully! User: admin, Pass: admin123');
    } catch (err) {
        console.log('Admin user might already exist or error occurred:', err.message);
    } finally { await connection.end(); }
}
createAdmin();