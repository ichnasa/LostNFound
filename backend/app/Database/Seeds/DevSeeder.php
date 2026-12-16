<?php

namespace App\Database\Seeds;

use App\Models\ReportModel;
use App\Models\UserModel;
use CodeIgniter\Database\Seeder;

/**
 * Seeder development agar Anggota 2 & 3 dapat langsung menguji endpoint
 * tanpa menunggu fitur Auth selesai.
 */
class DevSeeder extends Seeder
{
    public function run(): void
    {
        $userModel = new UserModel();

        $mahasiswa = $userModel->where('email', 'dev@ulm.ac.id')->first();
        if (! $mahasiswa) {
            $mahasiswaId = $userModel->insert([
                'nim'           => '2311016210001',
                'name'          => 'Budi Dev',
                'email'         => 'dev@ulm.ac.id',
                'password_hash' => password_hash('password123', PASSWORD_DEFAULT),
                'phone'         => '081234567890',
                'role'          => 'mahasiswa',
                'api_token'     => 'dev-token-mahasiswa',
            ]);
        } else {
            $mahasiswaId = $mahasiswa['id'];
        }

        $admin = $userModel->where('email', 'admin@ulm.ac.id')->first();
        if (! $admin) {
            $adminId = $userModel->insert([
                'nim'           => null,
                'name'          => 'Petugas Kampus',
                'email'         => 'admin@ulm.ac.id',
                'password_hash' => password_hash('password123', PASSWORD_DEFAULT),
                'phone'         => '081200000001',
                'role'          => 'admin',
                'api_token'     => 'dev-token-admin',
            ]);
        } else {
            $adminId = $admin['id'];
        }

        $reportModel = new ReportModel();
        if ($reportModel->countAllResults() === 0) {
            $now = date('Y-m-d H:i:s');
            $samples = [
                [
                    'user_id'              => $mahasiswaId,
                    'report_type'          => 'lost',
                    'title'                => 'KTM Hilang - Budi Dev',
                    'category'             => 'identitas',
                    'description'          => 'Tercecer di sekitar Gedung Fasilkom Lt. 2.',
                    'location'             => 'Gedung Fasilkom Lt. 2',
                    'event_date'           => $now,
                    'extracted_nim'        => '2311016210001',
                    'extracted_owner_name' => 'Budi Dev',
                    'keywords'             => 'ktm,2311016210001,budi,fasilkom',
                    'status'               => 'open',
                ],
                [
                    'user_id'              => $adminId,
                    'report_type'          => 'found',
                    'title'                => 'Ditemukan KTM NIM 2311016210001',
                    'category'             => 'identitas',
                    'description'          => 'Ditemukan di meja baca Perpustakaan Pusat.',
                    'location'             => 'Perpustakaan Pusat Lt. 1',
                    'event_date'           => $now,
                    'ocr_raw_text'         => "KARTU TANDA MAHASISWA\nNIM: 2311016210001\nNama: Budi Dev",
                    'extracted_nim'        => '2311016210001',
                    'extracted_owner_name' => 'Budi Dev',
                    'keywords'             => 'ktm,2311016210001,budi,perpustakaan',
                    'status'               => 'open',
                ],
                [
                    'user_id'              => $mahasiswaId,
                    'report_type'          => 'lost',
                    'title'                => 'Buku Pemrograman Mobile Flutter',
                    'category'             => 'buku_dokumen',
                    'description'          => 'Sampul biru, ada nama di halaman depan.',
                    'location'             => 'Ruang Kuliah 3B',
                    'event_date'           => $now,
                    'keywords'             => 'buku,flutter,pemrograman,mobile',
                    'status'               => 'open',
                ],
            ];

            foreach ($samples as $row) {
                $reportModel->insert($row);
            }
        }
    }
}
