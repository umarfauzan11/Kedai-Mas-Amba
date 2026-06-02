```markdown
# User Manual — Kedai Mas Amba

## 1. Pendahuluan
- Nama aplikasi
- Deskripsi singkat
- Teknologi yang digunakan (Express.js, MySQL, Flutter)

## 2. Instalasi
- Backend: Node.js, MySQL, npm install, npm run seed
- Frontend: Flutter, flutter pub get, flutter run

## 3. Akun Default
- Admin: username=admin, password=admin123
- User: username=user, password=user123

## 4. Fitur
### 4.1 Login & Register
- Cara login
- Cara register

### 4.2 Admin
- Dashboard
- Kelola Kategori (CRUD)
- Kelola Produk (CRUD + upload gambar)
- Lihat Transaksi

### 4.3 User
- Lihat Produk
- Checkout/Beli
- Riwayat Transaksi

## 5. API Endpoints
- Daftar semua endpoint
- Cara pakai di Postman
```

---

### Cara buat:

1. __ERD__: Buka [dbdiagram.io](https://dbdiagram.io), paste kode ini:

```table
users {
  id int pk
  username varchar(50)
  email varchar(100)
  password varchar(255)
  full_name varchar(100)
  role enum
  created_at timestamp
  updated_at timestamp
}

categories {
  id int pk
  name varchar(50)
  description text
  created_at timestamp
  updated_at timestamp
}

products {
  id int pk
  name varchar(100)
  description text
  price decimal
  stock int
  category_id int fk
  image varchar(255)
  is_active tinyint
  created_at timestamp
  updated_at timestamp
}

transactions {
  id int pk
  invoice_number varchar(20)
  user_id int fk
  customer_name varchar(255)
  total_amount decimal
  payment_amount decimal
  change_amount decimal
  transaction_date timestamp
}

transaction_items {
  id int pk
  transaction_id int fk
  product_id int fk
  quantity int
  price decimal
}

users ||--o{ transactions : "makes"
categories ||--o{ products : "has"
products ||--o{ transaction_items : "contains"
transactions ||--o{ transaction_items : "contains"
```
