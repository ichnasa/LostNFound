# Desain Database — LostNFound

Database relasional (**MySQL / MariaDB** sebagai default tim, juga kompatibel dengan SQLite3) dengan 3 tabel utama.

## Tabel `users`
```sql
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nim VARCHAR(30) NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NULL,
    role ENUM('mahasiswa', 'admin') NOT NULL DEFAULT 'mahasiswa',
    api_token VARCHAR(128) NULL,
    created_at DATETIME NULL,
    updated_at DATETIME NULL
);
```

## Tabel `reports`
Menyimpan laporan *lost*/*found* beserta hasil mentah & hasil olahan Google ML Kit (`extracted_nim`, `extracted_owner_name`, `keywords`).

```sql
CREATE TABLE reports (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    report_type ENUM('lost', 'found') NOT NULL,
    title VARCHAR(150) NOT NULL,
    category ENUM('identitas', 'elektronik', 'buku_dokumen', 'aksesoris', 'lainnya') NOT NULL DEFAULT 'lainnya',
    description TEXT NULL,
    location VARCHAR(150) NOT NULL,
    event_date DATETIME NOT NULL,
    image_url VARCHAR(255) NULL,
    ocr_raw_text TEXT NULL,
    extracted_nim VARCHAR(30) NULL,
    extracted_owner_name VARCHAR(100) NULL,
    keywords TEXT NULL,
    status ENUM('open', 'matched', 'claimed', 'closed') NOT NULL DEFAULT 'open',
    created_at DATETIME NULL,
    updated_at DATETIME NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
```

## Tabel `claims`
Menyimpan pengajuan klaim barang beserta status verifikasinya.

```sql
CREATE TABLE claims (
    id INT AUTO_INCREMENT PRIMARY KEY,
    report_id INT NOT NULL,
    claimer_id INT NOT NULL,
    proof_description TEXT NOT NULL,
    status ENUM('pending', 'approved', 'rejected') NOT NULL DEFAULT 'pending',
    verified_by INT NULL,
    created_at DATETIME NULL,
    updated_at DATETIME NULL,
    FOREIGN KEY (report_id) REFERENCES reports(id) ON DELETE CASCADE,
    FOREIGN KEY (claimer_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (verified_by) REFERENCES users(id) ON DELETE SET NULL
);
```
