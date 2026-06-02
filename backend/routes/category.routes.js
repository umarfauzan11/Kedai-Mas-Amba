const express = require('express')
const router = express.Router()

const categoryController = require('../controller/category.controller')
const upload = require('../middlewares/upload')

router.post('/', upload.none(), categoryController.createCategory)
router.get('/', categoryController.getCategories)
router.get('/export', categoryController.exportCategory)
router.get('/:id', categoryController.getCategory)
router.put('/:id', upload.none(), categoryController.updateCategory)
router.delete('/:id', categoryController.deleteCategory)

module.exports = router