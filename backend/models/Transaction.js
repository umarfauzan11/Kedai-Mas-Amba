const pool = require('../config/database');

// SELECT : PILIH TABLE
// FROM AS = ALIASI NAMA
// LEFT JOIN = NYATUIN TABLE 1 DENGAN LAINNYA (HUBUNGAN FOREIGN KEY)
// ORDER = URUTAN SECARA DESCENDING (LATEST )

class Transaction {
    static async findAll() {
        const [rows] = await pool.query(`
        SELECT t.*, u.full_name as user_name 
        FROM transactions AS t 
        LEFT JOIN users u ON t.user_id = u.id 
        ORDER BY t.id DESC
    `);
        return rows;
    }

    static async findById(id) {
        const [rows] = await pool.query(`
            SELECT t.*, u.full_name as user_name 
            FROM transactions AS t 
            LEFT JOIN users u ON t.user_id = u.id 
            WHERE t.id = ?
        `, [id]);
        return rows[0];
    }

    static async findByUserId(userId) {
        const [rows] = await pool.query(`
        SELECT t.*, u.full_name as user_name 
        FROM transactions AS t 
        LEFT JOIN users u ON t.user_id = u.id 
        WHERE t.user_id = ?
        ORDER BY t.id DESC
    `, [userId]);
        return rows;
    }


    static async findItems(transactionId) {
        const [rows] = await pool.query(`
            SELECT ti.*, p.name as product_name, p.price 
            FROM transaction_items AS ti 
            LEFT JOIN products p ON ti.product_id = p.id 
            WHERE ti.transaction_id = ?
        `, [transactionId]);
        return rows;
    }

    static async create(data, items) {
        const conn = await pool.getConnection();
        try {
            await conn.beginTransaction();

            const { invoice_number, user_id, customer_name, total_amount, payment_amount, change_amount } = data;
            const [result] = await conn.query(
                'INSERT INTO transactions (invoice_number, user_id, customer_name, total_amount, payment_amount, change_amount) VALUES (?, ?, ?, ?, ?, ?)',
                [invoice_number, user_id, customer_name || null, total_amount, payment_amount, change_amount]
            );
            const transactionId = result.insertId;

            // Insert items + kurangi stock
            for (const item of items) {
                await conn.query(
                    'INSERT INTO transaction_items (transaction_id, product_id, quantity, price) VALUES (?, ?, ?, ?)',
                    [transactionId, item.product_id, item.quantity, item.price]
                );

                const [stockResult] = await conn.query(
                    'UPDATE products SET stock = stock - ? WHERE id = ? AND stock >= ?',
                    [item.quantity, item.product_id, item.quantity]
                );

                if (!stockResult || stockResult.affectedRows === 0) {
                    const err = new Error(`Insufficient stock for product_id=${item.product_id}`);
                    err.code = 'INSUFFICIENT_STOCK';
                    throw err;
                }
            }

            await conn.commit();
            return transactionId;
        } catch (err) {
            await conn.rollback();
            throw err;
        } finally {
            conn.release();
        }
    }
}

module.exports = Transaction;