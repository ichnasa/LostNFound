<?php

namespace App\Controllers\Api;

use App\Models\UserModel;
use CodeIgniter\HTTP\ResponseInterface;

class AuthController extends BaseApiController
{
    /**
     * POST /api/auth/register
     */
    public function register(): ResponseInterface
    {
        // 1. Ambil data request
        $data = $this->getRequestData();

        $name = trim($data['name'] ?? '');
        $email = strtolower(trim($data['email'] ?? ''));
        $password = $data['password'] ?? '';
        $nim = trim($data['nim'] ?? '');
        $phone = trim($data['phone'] ?? '');

        // 2. Validasi input
        $errors = [];

        if ($name === '') {
            $errors['name'] = 'Nama wajib diisi.';
        } elseif (mb_strlen($name) > 100) {
            $errors['name'] = 'Nama maksimal 100 karakter.';
        }

        if ($email === '') {
            $errors['email'] = 'Email wajib diisi.';
        } elseif (! filter_var($email, FILTER_VALIDATE_EMAIL)) {
            $errors['email'] = 'Format email tidak valid.';
        } elseif (strlen($email) > 120) {
            $errors['email'] = 'Email maksimal 120 karakter.';
        }

        if (! is_string($password) || strlen($password) < 8) {
            $errors['password'] = 'Password minimal 8 karakter.';
        }

        if ($nim !== '') {
            if (strlen($nim) > 30) {
                $errors['nim'] = 'NIM maksimal 30 karakter.';
            } elseif (! preg_match('/^[A-Za-z0-9\-]{5,30}$/', $nim)) {
                $errors['nim'] = 'NIM harus 5-30 karakter huruf/angka.';
            }
        }

        if ($phone !== '') {
            if (strlen($phone) > 20) {
                $errors['phone'] = 'Nomor telepon maksimal 20 karakter.';
            } elseif (! preg_match('/^[0-9+\-\s()]{8,20}$/', $phone)) {
                $errors['phone'] = 'Format nomor telepon tidak valid (8-20 digit).';
            }
        }

        if ($errors !== []) {
            return $this->respondError(
                'Validasi gagal.',
                $errors,
                422
            );
        }

        // 3. Inisialisasi model
        $userModel = new UserModel();

        // 4. Periksa email duplikat
        if ($userModel->where('email', $email)->first()) {
            return $this->respondError(
                'Email sudah terdaftar.',
                ['email' => 'Gunakan email lain.'],
                409
            );
        }

        // 5. Periksa NIM duplikat jika diisi
        if ($nim !== '' && $userModel->where('nim', $nim)->first()) {
            return $this->respondError(
                'NIM sudah terdaftar.',
                ['nim' => 'Gunakan NIM lain.'],
                409
            );
        }

        // 6. Buat token autentikasi
        $token = bin2hex(random_bytes(32));

        // 7. Simpan pengguna
        $userData = [
            'name'          => $name,
            'email'         => $email,
            'password_hash' => password_hash(
                $password,
                PASSWORD_DEFAULT
            ),
            'nim'           => $nim !== '' ? $nim : null,
            'phone'         => $phone !== '' ? $phone : null,
            'role'          => 'mahasiswa',
            'api_token'     => $token,
        ];

        $userId = $userModel->insert($userData, true);

        if ($userId === false) {
            return $this->respondError(
                'Registrasi gagal. Silakan coba kembali.',
                [],
                500
            );
        }

        // 8. Ambil data pengguna
        $user = $userModel->find($userId);

        if (! $user) {
            return $this->respondError(
                'Akun berhasil dibuat, tetapi data gagal diambil.',
                [],
                500
            );
        }

        // 9. Kirim response
        return $this->respondSuccess(
            [
                'token' => $token,
                'user'  => $this->sanitizeUser($user),
            ],
            'Registrasi berhasil.',
            201
        );
    }

    /**
     * POST /api/auth/login
     */

    public function login(): ResponseInterface
    {
        // 1. Ambil data request
        $data = $this->getRequestData();

        $email = $data['email'] ?? '';
        $password = $data['password'] ?? '';

        // 2. Validasi input
        $errors = [];

        if (! is_string($email) || trim($email) === '') {
            $errors['email'] = 'Email wajib diisi.';
        }

        if (! is_string($password) || $password === '') {
            $errors['password'] = 'Password wajib diisi.';
        }

        if ($errors !== []) {
            return $this->respondError(
                'Validasi gagal.',
                $errors,
                422
            );
        }

        $email = strtolower(trim($email));

        // 3. Cari pengguna berdasarkan email
        $userModel = new UserModel();

        $user = $userModel
            ->where('email', $email)
            ->first();

        // 4. Periksa email dan password
        if (
            ! $user ||
            ! password_verify($password, $user['password_hash'])
        ) {
            return $this->respondError(
                'Email atau password salah.',
                [],
                401
            );
        }

        // 5. Gunakan token yang sudah ada.
        // Jika belum memiliki token, buat token baru.
        $token = $user['api_token'] ?? '';

        if ($token === '') {
            $token = bin2hex(random_bytes(32));

            $userModel->update($user['id'], [
                'api_token' => $token,
            ]);
        }

        // 6. Kirim response
        return $this->respondSuccess(
            [
                'token' => $token,
                'user'  => $this->sanitizeUser($user),
            ],
            'Login berhasil.'
        );
    }


    /**
     * GET /api/auth/me
     */
    public function me(): ResponseInterface
    {
        $user = $this->getAuthenticatedUser();

        if (! $user) {
            return $this->respondError(
                'Tidak terotorisasi.',
                [],
                401
            );
        }

        return $this->respondSuccess(
            ['user' => $this->sanitizeUser($user)],
            'Profil berhasil diambil'
        );
    }
}
