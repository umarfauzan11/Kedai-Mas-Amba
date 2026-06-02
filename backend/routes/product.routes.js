const express = require('express')
const router = express.Router()

const productController = require('../controller/product.controller')
const upload = require('../middlewares/upload')
//adminonly
const { adminOnly } = require('../middlewares/auth');

router.post('/', adminOnly, upload.single('image'), productController.createProduct)
router.get('/', productController.getProducts)
router.get('/export', productController.exportProduct)
router.get('/:id', productController.getProduct)
router.put('/:id', adminOnly, upload.single('image'), productController.updateProduct)
router.delete('/:id', adminOnly, productController.deleteProduct)

module.exports = router