const Transaction = require("../models/Transaction");
const { response } = require("../helpers/response.formatter");
const Validator = require("fastest-validator");
const v = new Validator();

const { exportKeExcel } = require('../services/excel.service');

module.exports = {
    createTransaction: async (req, res) => {
        try {
            const { customer_name, total_amount, payment_amount, items } = req.body;

            // Buat invoice number otomatis
            const invoiceNumber = 'INV-' + Date.now();

            // Hitung total dari items
            let total = 0;
            if (items && items.length > 0) {
                for (const item of items) {
                    total += item.price * item.quantity;
                }
            }

            const transactionId = await Transaction.create({
                invoice_number: invoiceNumber,
                user_id: req.userId,
                customer_name: customer_name || '',
                total_amount: total_amount || total,
                payment_amount: payment_amount || total,
                change_amount: (payment_amount || total) - (total_amount || total),
            }, items || []);

            const transaction = await Transaction.findById(transactionId);
            return res.status(201).json(response(201, 'created', transaction));
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    },


    getTransactions: async (req, res) => {
        try {
            const userRole = req.userRole;  //dari middleware atuh
            const userId = req.userId;

            let transactions;
            if (userRole === 'admin') {
                //admin lihat semua
                transactions = await Transaction.findAll();
            } else {
                //user biasa hanya lihat miliknya
                transactions = await Transaction.findByUserId(userId);
            }

            return res.status(200).json(response(200, 'success', transactions));
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    },


    getTransaction: async (req, res) => {
        try {
            const { id } = req.params;
            const transaction = await Transaction.findById(id);
            if (!transaction) return res.status(404).json(response(404, 'data not found'));

            const items = await Transaction.findItems(id);
            return res.status(200).json(response(200, 'success', { ...transaction, items }));
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    },

    exportTransaction: async (req, res) => {
        try {
            const transactions = await Transaction.findAll();

            //definisiin kolom excel
            const column = [
                { header: 'ID', key: 'id', width: 10 },
                { header: 'Kasir', key: 'user_name', width: 20 },
                { header: 'Customer', key: 'customer_name', width: 20 },
                { header: 'Total', key: 'total', width: 25 },
                { header: 'Metode Bayar', key: 'payment_method', width: 15 },
                { header: 'Tanggal', key: 'created_at', width: 10 },
            ];

            //export nya
            const workbook = await exportKeExcel(transactions, column, 'Data Transaksi');

            //set header response sbg file excel
            res.setHeader('Content-Type', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
            res.setHeader('Content-Disposition', 'attachment; filename=transaksinyawok.xlsx');

            await workbook.xlsx.write(res);
            res.end();
        } catch (error) {
            return res.status(500).json(response(500, 'server error', error.message));
        }
    }
}