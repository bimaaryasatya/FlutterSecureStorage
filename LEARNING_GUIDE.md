# Panduan Belajar Aplikasi Secure Storage (Real API Version)

Selamat datang di panduan kode untuk aplikasi **Secure Storage Demo**. Dokumen ini telah diperbarui untuk mencerminkan integrasi dengan **Real API** (bukan simulasi lagi).

---

## 📱 Apa itu Aplikasi Ini?

Aplikasi ini adalah contoh implementasi autentikasi modern di Flutter yang mencakup:
1.  **Login & Register UI**: Form input dengan validasi (Nama, Email, Password).
2.  **HTTP Request**: Berkomunikasi dengan server backend asli (`freeapi.tahuaci.com`).
3.  **JSON Parsing**: Mengolah data response dari API.
4.  **Secure Storage**: Menyimpan Token JWT yang didapat dari server dengan aman di perangkat.

---

## 📂 Struktur Project

File-file utama di folder `lib/`:

*   **`services/auth_service.dart`**: Komponen terpenting. Menggunakan paket `http` untuk mengirim request POST ke server dan `flutter_secure_storage` untuk menyimpan token.
*   **`screens/login_screen.dart`**: UI Login (menggunakan Email & Password).
*   **`screens/register_screen.dart`**: UI Register (menggunakan Nama, Email, & Password).
*   **`screens/home_screen.dart`**: Dashboard yang hanya bisa diakses jika memiliki token valid.

---

## 🧠 Cara Kerja Aplikasi (Walkthrough)

### 1. API Integration (`auth_service.dart`)
Kita menggunakan paket `http` untuk berinteraksi dengan dunia luar.

**Base URL**: `https://freeapi.tahuaci.com/api`

#### Proses Login
1.  User memasukkan Email & Password.
2.  Aplikasi mengirim **POST Request** ke `/api/login`.
3.  Server merespon dengan JSON. Jika sukses, JSON berisi:
    *   `token`: Kunci akses rahasia.
    *   `user`: Data profil user.

> **Kode Relevan:**
> ```dart
> final response = await http.post(
>   Uri.parse('$_baseUrl/login'),
>   body: {
>     'email': email,
>     'password': password,
>   },
> );
> ```

#### Proses Register
1.  User mengisi Nama, Email, dan Password.
2.  Aplikasi mengirim **POST Request** ke `/api/register`.
3.  Jika sukses (Status Code 201), server langsung mengembalikan token sehingga user bisa langsung masuk tanpa login ulang.

### 2. Menyimpan Token dengan Aman
Token JWT dari server adalah "tiket" masuk user. Jika token ini hilang atau dicuri, orang lain bisa menyamar sebagai user tersebut.

Oleh karena itu, kita **TIDAK** menyimpannya di Shared Preferences (yang mudah dibaca bila HP di-root). Kita menggunakan **Secure Storage**:
*   **Android**: Disimpan di Keystore.
*   **iOS**: Disimpan di Keychain.

> **Menyimpan:**
> ```dart
> await _storage.write(key: 'jwt_token', value: token);
> ```
> **Mengambil (untuk cek login):**
> ```dart
> final token = await _storage.read(key: 'jwt_token');
> ```

### 3. Session Flow
1.  **Splash/Start**: Saat aplikasi dibuka, cek apakah ada token di storage.
2.  **Home Page**: Jika ada token, langsung ke Home. Token ditampilkan di layar (untuk demo).
3.  **Logout**: Menghapus token dari storage (`_storage.deleteAll()`) dan menendang user kembali ke halaman Login.

---

## 🔑 Konsep Penting

### 1. HTTP Status Codes
Penting untuk mengecek `response.statusCode`:
*   **200 OK**: Request sukses (Login berhasil).
*   **201 Created**: Data berhasil dibuat (Register berhasil).
*   **401 Unauthorized**: Gagal login (Email/salah password).
*   **422 Unprocessable Entity**: Validasi gagal (misal email sudah terdaftar).

### 2. Asynchronous (`async`/`await`)
Komunikasi internet tidak instan. Kita wajib menggunakan `await` saat memanggil `http.post` agar aplikasi menunggu jawaban server sebelum lanjut ke baris berikutnya.

---

## 🚀 Tantangan Selanjutnya
Cobalah kembangkan aplikasi ini:
1.  **Error Handling UI**: Tampilkan pesan error spesifik dari API (misal: "Email sudah dipakai") ke user menggunakan SnackBar.
2.  **Auto Refresh Token**: Token biasanya punya masa berlaku (*expired*). Pelajari cara memperbarui token secara otomatis.
3.  **Get Data**: Gunakan token untuk mengambil data resep (`GET /api/recipes`) dari server yang sama.

Selamat belajar!
