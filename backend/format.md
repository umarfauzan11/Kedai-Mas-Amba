# Format Backend Express.js — Analisis Menyeluruh

> **Proyek:** Sistem Manajemen Kedai Mas Amba  
> **Nama Proyek:** backend-kedai  
> **Framework:** Express.js (Node.js)  
> **Database:** MySQL (via mysql2 raw query)  
> **Auth:** JWT (JSON Web Token)  
> **File Upload:** Multer  
> **Validasi:** fastest-validator  
> **Base URL:** http://localhost:5000

---

## 1. Struktur Folder & Penamaan

```
backend-kedai/
├── app.js                    # Entry point (ganti dari index.js)
├── package.json              # Dependencies
├── .env                      # Konfigurasi
├── .gitignore                # File yang diabaikan Git
│
├── config/
│   ├── base.config.js        # Konfigurasi umum
│   ├── config.js             # Konfigurasi database
│   └── database.js           #   BARU: Koneksi MySQL pool
│
├── models/                   # Class-based raw query
│   ├── User.js               #   model user (class)
│   ├── Category.js           #   BARU: model kategori
│   ├── Product.js            #   BARU: model produk
│   └── Transaction.js        #   BARU: model transaksi
│
├── controller/               # Kebab-case (.controller.js)
│   ├── auth.controller.js    #   register, login, profile
│   ├── category.controller.js#   CRUD kategori
│   ├── product.controller.js #   CRUD produk + upload
│   └── transaction.controller.js #   CRUD transaksi
│
├── routes/                   # Kebab-case (.routes.js)
│   ├── auth.routes.js        #  
│   ├── category.routes.js    #  
│   ├── product.routes.js     #  
│   └── transaction.routes.js #  
│
├── middlewares/              # Plural (spt standar)
│   ├── auth.js               # verifyToken
│   └── upload.js             # Multer disk storage
│
├── helpers/
│   └── response.formatter.js # Format { status, message, data? }
│
└── uploads/                  # Folder upload
```

### Perubahan Penamaan dari Awal ke Standar

| Awal (kedai) | Standar (format.md) | Status |
|-------------|---------------------|--------|
| `index.js` | `app.js` |   diubah |
| `middleware/` | `middlewares/` |   diubah |
| `routes/authRoutes.js` | `routes/auth.routes.js` |   diubah |
| `middleware/authMiddleware.js` | `middlewares/auth.js` |   diubah |
| `utils/generateToken.js` | (tidak ada) |   dihapus |
| Tidak ada `uploads/` | Ada `uploads/` |   ditambah |
| Tidak ada `.gitignore` | Ada `.gitignore` |   ditambah |

### Yang TETAP untuk Kedai (Bukan Inventaris)

-   Database: `kedai_mas_amba` (bukan db_inventaris)
-   Tabel: `users`, `categories`, `products`, `transactions`, `transaction_items`
-   Model: Class-based raw query (bukan Sequelize ORM)
-   Controller: register, login, profile (bukan hanya login)
-   Route prefix: `/login`, `/categories`, `/products`, `/transactions`
-   Auth: register + login + getProfile + JWT 24h

---

## 2. Dependencies

| Package | Fungsi |
|---------|--------|
| cors | Middleware CORS |
| dotenv | Baca file .env |
| express | Framework web |
| fastest-validator | Validasi input |
| jsonwebtoken | JWT token |
| multer | Upload file |
| mysql2 | Driver MySQL |
| nodemon | Auto-restart |
| password-hash | Hashing password |

---

## 3. Entry Point (`app.js`)

```javascript
app.use('/login', authRoutes)                    // Tanpa auth
app.use('/categories', verifyToken, categoryRoutes)  // Perlu auth
app.use('/products', verifyToken, productRoutes)     // Perlu auth
app.use('/transactions', verifyToken, transactionRoutes) // Perlu auth
```

---

## 4. Endpoints

### Auth (`/login`)
| Method | Endpoint | Auth | Fungsi |
|--------|----------|------|--------|
| POST | `/login/register` | ✗ | Register user baru |
| POST | `/login` | ✗ | Login, dapat token |
| GET | `/login/profile` | ✓ | Lihat profile sendiri |

### Categories (`/categories`)
| Method | Endpoint | Fungsi |
|--------|----------|--------|
| POST | `/categories` | Buat kategori |
| GET | `/categories` | Semua kategori |
| GET | `/categories/:id` | Detail kategori |
| PUT | `/categories/:id` | Update kategori |
| DELETE | `/categories/:id` | Hapus kategori |

### Products (`/products`)
| Method | Endpoint | Middleware | Fungsi |
|--------|----------|-----------|--------|
| POST | `/products` | upload image | Buat produk |
| GET | `/products` | - | Semua produk (search & sort) |
| GET | `/products/:id` | - | Detail produk |
| PUT | `/products/:id` | upload image | Update produk |
| DELETE | `/products/:id` | - | Hapus produk + file |

### Transactions (`/transactions`)
| Method | Endpoint | Fungsi |
|--------|----------|--------|
| POST | `/transactions` | Buat transaksi (dengan items) |
| GET | `/transactions` | Semua transaksi |
| GET | `/transactions/:id` | Detail transaksi + items |