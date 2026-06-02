const Category = require("../models/Category");
const { response } = require("../helpers/response.formatter");
const Validator = require("fastest-validator");
const v = new Validator();

const {exportKeExcel} = require('../services/excel.service');

module.exports = {
    createCategory: async (req, res) => {
        try {
            const { name, description } = req.body;

            const schema = { name: { type: "string", min: 2 } };
            const validate = v.validate({ name }, schema);
            if (validate.length > 0) {
                return res.status(400).json(response(400, 'error validasi', validate));
            }

            const id = await Category.create({ name, description });
            return res.status(201).json(response(201, 'created', { id, name, description }));
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    },

    getCategories: async (req, res) => {
        try {
            const categories = await Category.findAll();
            return res.status(200).json(response(200, 'success', categories));
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    },

    getCategory: async (req, res) => {
        try {
            const { id } = req.params;
            const category = await Category.findById(id);
            if (!category) {
                return res.status(404).json(response(404, 'data not found'));
            }
            return res.status(200).json(response(200, 'success', category));
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    },

    updateCategory: async (req, res) => {
        try {
            const { id } = req.params;
            const { name, description } = req.body;

            const category = await Category.findById(id);
            if (!category) {
                return res.status(404).json(response(404, 'data not found'));
            }

            await Category.update(id, { name, description });
            return res.status(200).json(response(200, 'updated'));
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    },

    deleteCategory: async (req, res) => {
        try {
            const { id } = req.params;
            const category = await Category.findById(id);
            if (!category) {
                return res.status(404).json(response(404, 'data not found'));
            }

            await Category.delete(id);
            return res.status(200).json(response(200, 'deleted'));
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    },

    exportCategory: async (req, res) => {
        try {
            const categories = await Category.findAll();

            //definisiin kolom excel
            const column = [
                {header: 'ID', key: 'id', width: 10},
                {header: 'Nama Category', key: 'name', width: 30},
                {header: 'Deskripsi', key: 'description', width: 45},
            ];

            //export nya
            const workbook = await exportKeExcel(categories, column, 'Data Kategori');

            //set header response sbg file excel
            res.setHeader('Content-Type', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
            res.setHeader('Content-Disposition', 'attachment; filename=categorynyawok.xlsx');

            await workbook.xlsx.write(res);
            res.end();
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    }
}