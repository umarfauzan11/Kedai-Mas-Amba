const Product = require("../models/Product");
const { response } = require("../helpers/response.formatter");
const Validator = require("fastest-validator");
const v = new Validator();
const fs = require('fs');
const path = require('path');
const {exportKeExcel} = require('../services/excel.service');

module.exports = {
    createProduct: async (req, res) => {
        try {
            const { name, price, stock, category_id, description } = req.body;

            const schema = {
                name: { type: "string", min: 2 },
                price: { type: "number", positive: true },
                stock: { type: "number", positive: true, integer: true },
                category_id: { type: "number", positive: true }
            };
            const data = { 
                name: name,
                price: Number(price), 
                stock: Number(stock), 
                category_id: Number(category_id) 
            };
            const validate = v.validate(data, schema);
            if (validate.length > 0) {
                return res.status(400).json(response(400, 'error validasi', validate));
            }

            const image = req.file ? req.file.filename : null;
            const id = await Product.create({ ...data, image, description });
            return res.status(201).json(response(201, 'created', { id, ...data, image, description }));
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    },

    getProducts: async (req, res) => {
        try {
            const { name, sortBy, order } = req.query;
            let products = await Product.findAll();

            if (name) {
                products = products.filter(p => p.name.toLowerCase().includes(name.toLowerCase()));
            }
            if (sortBy) {
                products.sort((a, b) => {
                    const valA = a[sortBy], valB = b[sortBy];
                    if (order === 'desc') return valA < valB ? 1 : -1;
                    return valA > valB ? 1 : -1;
                });
            }
            return res.status(200).json(response(200, 'success', products));
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    },

    getProduct: async (req, res) => {
        try {
            const { id } = req.params;
            const product = await Product.findById(id);
            if (!product) return res.status(404).json(response(404, 'data not found'));
            return res.status(200).json(response(200, 'success', product));
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    },

    updateProduct: async (req, res) => {
        try {
            const { id } = req.params;
            const { name, price, stock, category_id, description } = req.body;

            const product = await Product.findById(id);
            if (!product) return res.status(404).json(response(404, 'data not found'));

            const image = req.file ? req.file.filename : null;

            //update gambar
            if (req.file && product.image) {
                //current work directory
                const oldPath = path.join(process.cwd(), 'uploads', product.image);
                if (fs.existsSync(oldPath)) fs.unlinkSync(oldPath);
            }

            await Product.update(id, { name, price: Number(price), stock: Number(stock), category_id: Number(category_id), image, description });
            return res.status(200).json(response(200, 'updated'));
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    },

    deleteProduct: async (req, res) => {
        try {
            const { id } = req.params;
            const product = await Product.findById(id);
            if (!product) return res.status(404).json(response(404, 'data not found'));

            if (product.image) {
                const filePath = path.join(process.cwd(), 'uploads', product.image);
                if (fs.existsSync(filePath)) fs.unlinkSync(filePath);
            }

            //soft delete: nonaktifkan produk agar tidak hilang secara historis (FK transaction_items tetap aman)
            await Product.deactivate(id);
            return res.status(200).json(response(200, 'deleted'));
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    },
    
    exportProduct: async (req, res) => {
        try {
            const products = await Product.findAll();

            //definisiin kolom excel
            const column = [
                {header: 'ID', key: 'id', width: 10},
                {header: 'Nama Produk', key: 'name', width: 30},
                {header: 'Harga', key: 'price', width: 15},
                {header: 'Stok', key: 'stock', width: 10},
                {header: 'Kategori', key: 'category_name', width: 20},
                {header: 'Deskripsi', key: 'description', width: 40},
            ];

            //export nya
                const workbook = await exportKeExcel(products, column, 'Data Produk');

            //set header response sbg file excel
            res.setHeader('Content-Type', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
            res.setHeader('Content-Disposition', 'attachment; filename=productnyawok.xlsx');

            await workbook.xlsx.write(res);
            res.end();
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    }
};