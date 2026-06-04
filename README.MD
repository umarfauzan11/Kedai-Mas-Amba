# Kedai Mas Amba (Backend + Frontend)

Aplikasi **Kedai Mas Amba** adalah sistem manajemen kedai yang terdiri dari:
- **Backend**: API berbasis **Express.js (Node.js)** untuk autentikasi, manajemen kategori, produk, dan transaksi.
- **Frontend**: Aplikasi **Flutter** untuk login/register dan mengelola data (kategori/produk/transaksi) melalui API backend.

---

## Struktur Proyek

```
backend/
  app.js
  config/
  controller/
  models/
  routes/
  middlewares/
  helpers/
  services/
  uploads/

frontend/kedai_mas_amba/
  lib/
    config/
      api_config.dart
    services/
      auth_services.dart
      product_service.dart
      transaction_service.dart
    views/
  android/
  ios/
  web/
  windows/
  macos/
  linux/
```

---

## Fitur Utama

### Backend (Express)
- **Register & Login** menggunakan **JWT**
- **Autorisasi** berbasis middleware (`verifyToken`, `adminOnly`)
- **Kategori**: CRUD
- **Produk**: CRUD + **upload gambar**
- **Transaksi**: membuat transaksi dengan item (items)
- **Export Excel** untuk produk & kategori
- Static file untuk gambar: `uploads/`

### Frontend (Flutter)
- Login / Register
- Menyimpan token & role di `SharedPreferences`
- Mengakses endpoint produk/transaksi/kategori melalui service layer

---

## Prasyarat

### Backend
- Node.js (disarankan versi LTS)
- MySQL
- Paket dependency di `backend/`

### Frontend
- Flutter SDK
- Perangkat emulator / device (mobile) atau browser (web)

---

## Backend Setup & Run

1) Masuk ke folder backend:

```bash
cd backend
```

2) Install dependency:

```bash
npm install
```

3) Buat file `.env` di dalam folder `backend/` (contoh variabel):

```env
PORT=5000
WEB_NAME=Kedai Mas Amba
BASE_URL=http://localhost:5000
AUTH_SECRET=CHANGE_ME

DB_HOST=localhost
DB_PORT=3306
DB_USER=YOUR_DB_USER
DB_PASSWORD=YOUR_DB_PASSWORD
DB_NAME_DEVELOPMENT=YOUR_DB_NAME
DB_NAME_PRODUCTION=YOUR_DB_NAME
DB_DIALECT=mysql
```

> Sesuaikan nama database sesuai environment Anda.

4) Jalankan backend:

- Development (auto restart):

```bash
npm run dev
```

- Production:

```bash
npm start
```

Backend akan berjalan di:
- **Base URL**: `http://localhost:5000`
- Upload images ter-serve di: `/uploads/...`

---

## Frontend Setup & Run (Flutter)

1) Masuk ke folder frontend:

```bash
cd frontend/kedai_mas_amba
```

2) Jalankan aplikasi:

```bash
flutter pub get
flutter run
```

Catatan:
- Konfigurasi base URL backend ada di `lib/config/api_config.dart`:

```dart
static const String baseUrl = 'http://localhost:5000';
```

Pastikan backend sudah berjalan pada port yang sama.

---

## Alur Autentikasi (JWT)

1) **Register**
- Endpoint: `POST /login/register`
- Frontend: `AuthService.register()`

2) **Login**
- Endpoint: `POST /login`
- Frontend: `AuthService.login()`
- Backend mengembalikan:
  - `token`
  - data user termasuk `role`
- Frontend menyimpan token & role ke `SharedPreferences`:
  - `token`
  - `role`
  - `username`
  - `fullName`

3) **Akses endpoint protected**
- Token dikirim di header:

```
Authorization: Bearer <token>
```

---

## Endpoint Backend (Ringkasan)

### Root
- `GET /` : status API

### Auth (prefix `/login`)
- `POST /login/register`
- `POST /login` (login)
- `GET /login/profile` (protected)

### Categories (prefix `/categories`)
- `POST /categories` (admin)
- `GET /categories` (protected)
- `GET /categories/:id`
- `PUT /categories/:id` (admin)
- `DELETE /categories/:id` (admin)

### Products (prefix `/products`)
- `POST /products` (protected, mendukung upload image via multipart)
- `GET /products`
- `GET /products/:id`
- `PUT /products/:id` (protected)
- `DELETE /products/:id` (protected)

> Static image terakses lewat `GET /uploads/<filename>`

### Transactions (prefix `/transactions`)
- `POST /transactions`
- `GET /transactions`
- `GET /transactions/:id`

### Export Excel
- `GET /export/products` : `produk.xlsx`
- `GET /export/categories` : `categories.xlsx`

---

## Upload Gambar Produk

- Backend menambahkan static middleware:

```js
app.use('/uploads', express.static('uploads'))
```

- Frontend mengirim gambar sebagai `multipart/form-data` (melalui `http.MultipartRequest`).
- Contoh payload (service frontend):
  - field: `name`, `price`, `stock`, `category_id`, `description`
  - file: `image` (dikirim dari bytes jika tersedia)

---

## Troubleshooting

1) **Frontend tidak bisa connect ke backend**
- Pastikan backend berjalan di `http://localhost:5000`
- Pastikan `api_config.dart` sesuai port backend

2) **401/403 unauthorized**
- Pastikan token tersimpan (login terlebih dahulu)
- Pastikan role user sesuai (untuk endpoint admin)

3) **Upload gambar gagal**
- Pastikan backend folder `backend/uploads/` ada dan dapat ditulis

---

## Versi & Informasi
- Versi API: `1.0.0` (lihat `GET /`)

---

## Lisensi

Dokumentasi ini mengikuti praktik umum pengembangan. Silakan tambahkan informasi lisensi proyek sesuai kebutuhan.
