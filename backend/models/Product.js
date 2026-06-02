const pool = require('../config/database');

class Product {
    static async findAll() {
        const [rows] = await pool.query(`
            SELECT p.*, c.name as category_name 
            FROM products p 
            LEFT JOIN categories c ON p.category_id = c.id 
            ORDER BY p.name ASC
        `);
        return rows;
    }

    // static async findAllFiltered(queryParams) {

    // }

    static async findById(id) {
        const [rows] = await pool.query(`
            SELECT p.*, c.name as category_name 
            FROM products p 
            LEFT JOIN categories c ON p.category_id = c.id 
            WHERE p.id = ?
        `, [id]);
        return rows[0];
    }

    static async create(data) {
        const { name, price, stock, category_id, image, description } = data;
        const [result] = await pool.query(
            'INSERT INTO products (name, price, stock, category_id, image, description) VALUES (?, ?, ?, ?, ?, ?)',
            [name, price, stock, category_id, image || null, description || null]
        );
        return result.insertId;
    }

    static async update(id, data) {
        const { name, price, stock, category_id, image, description } = data;
        let query = 'UPDATE products SET name = ?, price = ?, stock = ?, category_id = ?';
        const params = [name, price, stock, category_id];
        
        if (image) {
            query += ', image = ?';
            params.push(image);
        }
        query += ', description = ? WHERE id = ?';
        params.push(description || null, id);
        
        const [result] = await pool.query(query, params);
        return result.affectedRows;
    }

    static async delete(id) {
        const [result] = await pool.query('DELETE FROM products WHERE id = ?', [id]);
        return result.affectedRows;
    }

    static async reduceStock(id, quantity) {
        const [result] = await pool.query(
            'UPDATE products SET stock = stock - ? WHERE id = ? AND stock >= ?',
            [quantity, id, quantity]
        );
        return result.affectedRows;
    }
}

module.exports = Product;