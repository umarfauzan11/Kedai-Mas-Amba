const express = require('express')
const router = express.Router()
const upload = require('../middlewares/upload')
const authController = require('../controller/auth.controller')
const { verifyToken } = require('../middlewares/auth')

router.post('/register', upload.none(), authController.register)
router.post('/', upload.none(), authController.login)
router.get('/profile', verifyToken, authController.getProfile)

module.exports = router