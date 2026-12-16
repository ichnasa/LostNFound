<?php

namespace App\Database\Seeds;

use App\Models\ClaimModel;
use App\Models\ReportModel;
use App\Models\UserModel;
use CodeIgniter\Database\Seeder;

/**
 * Master Demo Seeder: mengisi data demo lengkap (3 user, 6 laporan berfoto & OCR,
 * kandidat auto-match, serta klaim pending & approved) untuk demonstrasi aplikasi.
 */
class MasterDemoSeeder extends Seeder
{
    public function run(): void
    {
        $db = db_connect();
        $db->query('SET FOREIGN_KEY_CHECKS = 0');
        $db->table('claims')->truncate();
        $db->table('reports')->truncate();
        $db->table('users')->truncate();
        $db->query('SET FOREIGN_KEY_CHECKS = 1');

        $userModel = new UserModel();
        $budiId = $userModel->insert([
            'nim'           => '2311016210001',
            'name'          => 'Budi Santoso',
            'email'         => 'budi@ulm.ac.id',
            'password_hash' => password_hash('password123', PASSWORD_DEFAULT),
            'phone'         => '081234567801',
            'role'          => 'mahasiswa',
            'api_token'     => 'demo-token-budi',
        ], true);

        $sitiId = $userModel->insert([
            'nim'           => '2311016210002',
            'name'          => 'Siti Aminah',
            'email'         => 'siti@ulm.ac.id',
            'password_hash' => password_hash('password123', PASSWORD_DEFAULT),
            'phone'         => '081234567802',
            'role'          => 'mahasiswa',
            'api_token'     => 'demo-token-siti',
        ], true);

        $adminId = $userModel->insert([
            'nim'           => null,
            'name'          => 'Petugas Pos Kampus',
            'email'         => 'admin@ulm.ac.id',
            'password_hash' => password_hash('password123', PASSWORD_DEFAULT),
            'phone'         => '081200000001',
            'role'          => 'admin',
            'api_token'     => 'demo-token-admin',
        ], true);

        $now = date('Y-m-d H:i:s');
        $reportModel = new ReportModel();

        // 1. Lost KTM Budi (akan cocok dengan #2)
        $lostKtmId = $reportModel->insert([
            'user_id'              => $budiId,
            'report_type'          => 'lost',
            'title'                => 'KTM Hilang - Budi Santoso',
            'category'             => 'identitas',
            'description'          => 'Hilang di sekitar koridor Gedung Fasilkom Lt. 2 setelah jam kuliah.',
            'location'             => 'Gedung Fasilkom Lt. 2',
            'event_date'           => $now,
            'image_url'            => null,
            'ocr_raw_text'         => null,
            'extracted_nim'        => '2311016210001',
            'extracted_owner_name' => 'Budi Santoso',
            'keywords'             => 'ktm,2311016210001,budi,santoso,fasilkom',
            'status'               => 'matched',
        ], true);

        // 2. Found KTM Budi oleh Siti (hasil ML Kit + foto, cocok dengan #1)
        $foundKtmId = $reportModel->insert([
            'user_id'              => $sitiId,
            'report_type'          => 'found',
            'title'                => 'KTM - Budi Santoso',
            'category'             => 'identitas',
            'description'          => 'Ditemukan di meja baca lantai 1 perpustakaan, sudah diamankan.',
            'location'             => 'Perpustakaan Pusat Lt. 1',
            'event_date'           => $now,
            'image_url'            => 'uploads/demo/demo_ktm_budi.jpg',
            'ocr_raw_text'         => "UNIVERSITAS LAMBUNG MANGKURAT\nKARTU TANDA MAHASISWA\nNIM: 2311016210001\nNama: Budi Santoso\nAlamat: Jl. Ahmad Yani Km 36",
            'extracted_nim'        => '2311016210001',
            'extracted_owner_name' => 'Budi Santoso',
            'keywords'             => 'ktm,2311016210001,budi,santoso,perpustakaan',
            'status'               => 'matched',
        ], true);

        // 3. Lost Buku Flutter oleh Budi
        $reportModel->insert([
            'user_id'              => $budiId,
            'report_type'          => 'lost',
            'title'                => 'Buku Pemrograman Mobile Flutter',
            'category'             => 'buku_dokumen',
            'description'          => 'Tertinggal di bangku baris depan setelah praktikum.',
            'location'             => 'Ruang Kuliah 3B',
            'event_date'           => $now,
            'image_url'            => 'uploads/demo/demo_buku_flutter.jpg',
            'extracted_owner_name' => 'Budi Santoso',
            'keywords'             => 'buku,pemrograman,mobile,flutter,budi',
            'status'               => 'open',
        ]);

        // 4. Found Buku Flutter oleh Admin (hasil ML Kit OCR)
        $reportModel->insert([
            'user_id'              => $adminId,
            'report_type'          => 'found',
            'title'                => 'Buku Pemrograman Mobile Flutter',
            'category'             => 'buku_dokumen',
            'description'          => 'Diserahkan mahasiswa ke Pos Keamanan Gedung Kuliah.',
            'location'             => 'Pos Keamanan Gedung Kuliah',
            'event_date'           => $now,
            'image_url'            => 'uploads/demo/demo_buku_flutter.jpg',
            'ocr_raw_text'         => "PEMROGRAMAN MOBILE FLUTTER\nState Management, REST API, Google ML Kit\nMilik: Budi Santoso",
            'extracted_owner_name' => 'Budi Santoso',
            'keywords'             => 'pemrograman,mobile,flutter,budi,santoso',
            'status'               => 'open',
        ]);

        // 5. Found Charger Laptop Asus oleh Admin
        $reportModel->insert([
            'user_id'              => $adminId,
            'report_type'          => 'found',
            'title'                => 'Charger Laptop Asus 65W',
            'category'             => 'elektronik',
            'description'          => 'Tertinggal di stopkontak meja tengah Lab Komputasi.',
            'location'             => 'Lab Komputasi Dasar',
            'event_date'           => $now,
            'image_url'            => 'uploads/demo/demo_laptop_asus.jpg',
            'ocr_raw_text'         => "ASUS 65W\nLaptop Power Adapter",
            'keywords'             => 'asus,65w,laptop,charger,adapter',
            'status'               => 'open',
        ]);

        // 6. Found Tumbler (sudah diklaim & disetujui)
        $claimedTumblerId = $reportModel->insert([
            'user_id'              => $sitiId,
            'report_type'          => 'found',
            'title'                => 'Tumbler Hitam ULM Tech',
            'category'             => 'aksesoris',
            'description'          => 'Ditemukan di meja kantin selatan.',
            'location'             => 'Kantin Kampus Selatan',
            'event_date'           => $now,
            'image_url'            => 'uploads/demo/demo_tumbler.jpg',
            'keywords'             => 'tumbler,hitam,ulm,tech,kantin',
            'status'               => 'claimed',
        ], true);

        $claimModel = new ClaimModel();
        // Klaim pending oleh Budi pada #2 (agar Siti/Admin bisa uji Setujui/Tolak)
        $claimModel->insert([
            'report_id'         => $foundKtmId,
            'claimer_id'        => $budiId,
            'proof_description' => 'KTM atas nama Budi Santoso NIM 2311016210001 prodi Ilmu Komputer, di belakang ada stiker lab.',
            'status'            => 'pending',
        ]);

        // Klaim approved pada #6
        $claimModel->insert([
            'report_id'         => $claimedTumblerId,
            'claimer_id'        => $budiId,
            'proof_description' => 'Tumbler hitam bertuliskan ULM TECH dengan goresan kecil di tutupnya.',
            'status'            => 'approved',
            'verified_by'       => $sitiId,
        ]);
    }
}
