const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');
require('dotenv').config();

async function setupDatabase() {
    console.log('🔄 Connecting to MySQL...');

    let connection;
    try {
        // Connect without database selected first to create it
        connection = await mysql.createConnection({
            host: process.env.DB_HOST || 'localhost',
            port: process.env.DB_PORT || 3306,
            user: process.env.DB_USER || 'root',
            password: process.env.DB_PASSWORD || ''
        });

        console.log('✅ Connected to MySQL server');

        const sqlFile = path.join(__dirname, 'database_setup.sql');
        const sqlContent = fs.readFileSync(sqlFile, 'utf8');

        // Split by semicolon, but be careful with triggers/procedures if any (none in this simple schema)
        // A simple split by ';' might break if ; is inside strings, but for this schema it should be mostly fine.
        // Better approach: use the multipleStatements option if possible, or just split carefully.
        // mysql2 supports multipleStatements: true in connection config.

        await connection.end();

        // Reconnect with multipleStatements enabled
        connection = await mysql.createConnection({
            host: process.env.DB_HOST || 'localhost',
            port: process.env.DB_PORT || 3306,
            user: process.env.DB_USER || 'root',
            password: process.env.DB_PASSWORD || '',
            multipleStatements: true
        });

        console.log('🚀 Executing SQL script...');
        await connection.query(sqlContent);

        console.log('✅ Database setup completed successfully!');

    } catch (error) {
        console.error('❌ Database setup failed:', error.message);
        if (error.code === 'ECONNREFUSED') {
            console.error('   -> Is MySQL running? Please start your MySQL server (e.g., XAMPP, WAMP, Docker).');
        }
    } finally {
        if (connection) await connection.end();
    }
}

setupDatabase();
