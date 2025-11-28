const bcrypt = require('bcryptjs');
const mysql = require('mysql2/promise');
require('dotenv').config();

const passwords = {
    'ceo': 'ceo123',
    'cfo': 'cfo123',
    'vp2': 'vp2123',
    'avp2': 'avp2123',
    'data_scientist': 'ds123',
    'pravin': 'pravin123'
};

async function generateAndUpdateHashes() {
    console.log('🔐 Generating password hashes...\n');

    const hashes = {};
    for (const [username, password] of Object.entries(passwords)) {
        const hash = await bcrypt.hash(password, 10);
        hashes[username] = hash;
        console.log(`${username}: ${hash}`);
    }

    console.log('\n📝 Updating database...');

    try {
        const connection = await mysql.createConnection({
            host: process.env.DB_HOST || 'localhost',
            port: process.env.DB_PORT || 3306,
            user: process.env.DB_USER || 'root',
            password: process.env.DB_PASSWORD || '',
            database: process.env.DB_NAME || 'arc_analytics'
        });

        for (const [username, hash] of Object.entries(hashes)) {
            await connection.query(
                'UPDATE users SET password_hash = ? WHERE username = ?',
                [hash, username]
            );
            console.log(`✅ Updated password for ${username}`);
        }

        await connection.end();
        console.log('\n✅ All passwords updated successfully!');
        console.log('\nYou can now login with:');
        console.log('  CEO: ceo / ceo123');
        console.log('  CFO: cfo / cfo123');
        console.log('  VP2: vp2 / vp2123');
        console.log('  AVP2: avp2 / avp2123');
        console.log('  Data Scientist: data_scientist / ds123');
        console.log('  Pravin: pravin / pravin123');

    } catch (error) {
        console.error('❌ Database error:', error.message);
        if (error.code === 'ECONNREFUSED') {
            console.error('   -> MySQL server is not running or connection refused');
        } else if (error.code === 'ER_NO_SUCH_TABLE') {
            console.error('   -> Users table does not exist. Run database_setup.sql first');
        }
    }
}

generateAndUpdateHashes();
