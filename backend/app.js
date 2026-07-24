const express = require('express')
const app = express()
const port = 5000
const cors = require('cors')
const db = require('./config/database')
const authRoutes = require('./routes/auth.routes')
const categoryRoutes = require('./routes/category.routes')
const productRoutes = require('./routes/product.routes')
const transactionRoutes = require('./routes/transaction.routes')
const { verifyToken, adminOnly } = require('./middlewares/auth')
const Category = require('./models/Category')

//buat test koneksi database
db.getConnection()
    .then(conn => {
        console.log("Database berhasil tersambung");
        conn.release();
    })
    .catch(err => console.error(err))

//middleware global
app.use(cors())
app.use(express.json())
app.use(express.urlencoded({ extended: true }))
//statis file gambarnya
app.use('/uploads', express.static('uploads'))

//routes
app.use('/login', authRoutes)
app.use('/categories', verifyToken, adminOnly, categoryRoutes)
app.use('/products', verifyToken, productRoutes)
app.use('/transactions', verifyToken, transactionRoutes)

app.get('/', (req, res) => {
    res.json({
        message: 'Sistem Manajemen Kedai API',
        version: '1.0.0',
        status: 'Running'
    });
})

app.get('/export/products', async (req, res) => {
    const { exportKeExcel } = require('./services/excel.service');
    const Product = require('./models/Product');

    const products = await Product.findAll();
    const column = [
        { header: 'ID', key: 'id', width: '10' },
        { header: 'Nama', key: 'name', width: '20' },
        { header: 'Harga', key: 'price', width: '15' },
        { header: 'Stok', key: 'stock', width: '10' },
        { header: 'Kategori', key: 'category_name', width: '25' },
    ];
    const workbook = await exportKeExcel(products, column, 'Produk');

    res.setHeader('Content-Type', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    res.setHeader('Content-Disposition', 'attachment; filename=produk.xlsx');
    await workbook.xlsx.write(res);
    res.end();
});

app.get('/export/categories', async (req, res) => {
    const { exportKeExcel } = require('./services/excel.service');
    const Category = require('./models/Category');

    const products = await Category.findAll();
    const column = [
        { header: 'ID', key: 'id', width: '10' },
        { header: 'Nama', key: 'name', width: '20' },
        { header: 'Deskripsi', key: 'description', width: '35' },
    ];
    const workbook = await exportKeExcel(products, column, 'Produk');

    res.setHeader('Content-Type', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    res.setHeader('Content-Disposition', 'attachment; filename=categories.xlsx');
    await workbook.xlsx.write(res);
    res.end();
});

app.listen(port, () => {
    console.log(`Kedai Mas Amba listening on port ${port}`)
});