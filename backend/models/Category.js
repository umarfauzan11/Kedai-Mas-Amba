const pool = require('../config/database');

class Category {
    static async findAll() {
        const [rows] = await pool.query('SELECT * FROM categories ORDER BY name ASC');
        return rows;
    }

    static async findById(id) {
        const [rows] = await pool.query('SELECT * FROM categories WHERE id = ?', [id]);
        return rows[0];
    }

    static async create(data) {
        const { name, description } = data;
        const [result] = await pool.query(
            'INSERT INTO categories (name, description) VALUES (?, ?)',
            [name, description || null]
        );
        return result.insertId;
    }

    static async update(id, data) {
        const { name, description } = data;
        const [result] = await pool.query(
            'UPDATE categories SET name = ?, description = ? WHERE id = ?',
            [name, description || null, id]
        );
        return result.affectedRows;
    }

    static async delete(id) {
        const [result] = await pool.query('DELETE FROM categories WHERE id = ?', [id]);
        return result.affectedRows;
    }
}

module.exports = Category;