# Kontrak REST API — LostNFound

Base URL Development: `http://localhost:8080/api` (Emulator Android: `http://10.0.2.2:8080/api`)  
Header standar: `Accept: application/json` dan `Authorization: Bearer <token>` (untuk endpoint terproteksi).

---

## Format Standar Response JSON
- **Sukses:** `{"success": true, "message": "...", "data": ..., "meta": {...}}`
- **Error:** `{"success": false, "message": "...", "errors": {...}}`

---

## 1. Autentikasi (Anggota 1)
| Method | Endpoint | Body / Keterangan | Auth |
| :--- | :--- | :--- | :--- |
| `POST` | `/auth/register` | `{name, email, password, nim?, phone?}` → `201` `{token, user}` | Publik |
| `POST` | `/auth/login` | `{email, password}` → `200` `{token, user}` | Publik |
| `GET` | `/auth/me` | Mengambil profil user aktif → `200` `{user}` | Bearer |

## 2. Laporan Lost & Found — Create (Anggota 2)
| Method | Endpoint | Body / Keterangan | Auth |
| :--- | :--- | :--- | :--- |
| `POST` | `/reports` | `multipart/form-data` atau JSON: `report_type` (`lost`\|`found`), `title`, `category`, `location`, `description?`, `event_date?`, `image?` (file), `ocr_raw_text?`, `extracted_nim?`, `extracted_owner_name?`, `keywords?` → `201` | Bearer |

## 3. Daftar, Detail, Update, Delete, Auto-Match & Claims (Anggota 3)
| Method | Endpoint | Query / Body / Keterangan | Auth |
| :--- | :--- | :--- | :--- |
| `GET` | `/reports` | Query opsional: `type`, `category`, `status`, `q`, `page`, `per_page` → `200` + `meta` | Publik |
| `GET` | `/reports/{id}` | Detail laporan → `200` | Publik |
| `PUT` | `/reports/{id}` | Update data / `status` (`open`\|`matched`\|`claimed`\|`closed`) → `200` | Bearer (Pemilik/Admin) |
| `DELETE` | `/reports/{id}` | Hapus laporan → `200` | Bearer (Pemilik/Admin) |
| `GET` | `/reports/{id}/matches` | Daftar kandidat laporan berlawanan tipe dengan `match_score` → `200` | Publik |
| `GET` | `/matches/check` | Cek kecocokan laporan *Lost* milik user (untuk `workmanager`) → `200` | Bearer |
| `GET` | `/reports/{id}/claims` | Daftar pengajuan klaim pada laporan → `200` | Bearer (Pemilik/Admin) |
| `POST` | `/reports/{id}/claims` | `{proof_description}` → `201` | Bearer |
| `PUT` | `/claims/{id}` | `{status: "approved"\|"rejected"}` (jika `approved`, status laporan jadi `claimed`) → `200` | Bearer (Pemilik/Admin) |

---

## Token Dummy Development (`DevSeeder`)
Untuk pengetesan paralel sebelum modul Auth selesai:
- Mahasiswa (`id=1`): `Authorization: Bearer dev-token-mahasiswa` (`dev@ulm.ac.id` / `password123`)
- Admin (`id=2`): `Authorization: Bearer dev-token-admin` (`admin@ulm.ac.id` / `password123`)
