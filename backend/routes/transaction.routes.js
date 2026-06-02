const express = require('express')
const router = express.Router()

const transactionController = require('../controller/transaction.controller')
const upload = require('../middlewares/upload')

router.post('/', upload.none(), transactionController.createTransaction)
router.get('/', transactionController.getTransactions)
router.get('/export', transactionController.exportTransaction)
router.get('/:id', transactionController.getTransaction)

module.exports = router