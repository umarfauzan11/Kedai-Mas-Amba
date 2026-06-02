const pool = require('../config/database');
const passwordHash = require('password-hash');

const seedUsers = async () => {
    try {
        console.log('Menjalankan seeder...');

        // Cek apakah admin sudah ada
        const [existingAdmin] = await pool.query(
            'SELECT * FROM users WHERE username = ?',
            ['admin']
        );

        if (existingAdmin.length === 0) {
            await pool.query(
                'INSERT INTO users (username, email, password, full_name, role) VALUES (?, ?, ?, ?, ?)',
                ['admin', 'admin@kedai.com', passwordHash.generate('admin123'), 'Administrator', 'admin']
            );
            console.log('  User admin berhasil dibuat');
            console.log('   Username: admin');
            console.log('   Password: admin123');
        } else {
            console.log(' User admin sudah ada, dilewati');
        }

        // Cek apakah user sudah ada
        const [existingUser] = await pool.query(
            'SELECT * FROM users WHERE username = ?',
            ['user']
        );

        if (existingUser.length === 0) {
            await pool.query(
                'INSERT INTO users (username, email, password, full_name, role) VALUES (?, ?, ?, ?, ?)',
                ['user', 'user@kedai.com', passwordHash.generate('user123'), 'User', 'user']
            );
            console.log('  User berhasil dibuat');
            console.log('   Username: User');
            console.log('   Password: user123');
        } else {
            console.log(' User sudah ada, dilewati');
        }

        console.log('  Seeder selesai!');
        process.exit(0);
    } catch (error) {
        console.error(' Error saat seeding:', error.message);
        process.exit(1);
    }
};

seedUsers();