<?php

namespace App\Controllers\Api;

use CodeIgniter\HTTP\ResponseInterface;

/**
 * TODO(Anggota 1): Implementasikan endpoint autentikasi sesuai docs/API_SPEC.md.
 */
class AuthController extends BaseApiController
{
    public function register(): ResponseInterface
    {
        return $this->respondError('TODO(Anggota 1): Implement POST /api/auth/register', [], 501);
    }

    public function login(): ResponseInterface
    {
        return $this->respondError('TODO(Anggota 1): Implement POST /api/auth/login', [], 501);
    }

    public function me(): ResponseInterface
    {
        $user = $this->getAuthenticatedUser();
        if (! $user) {
            return $this->respondError('Tidak terotorisasi.', [], 401);
        }
        return $this->respondSuccess($this->sanitizeUser($user), 'Profil berhasil diambil');
    }
}
