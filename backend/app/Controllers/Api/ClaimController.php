<?php

namespace App\Controllers\Api;

use CodeIgniter\HTTP\ResponseInterface;

/**
 * TODO(Anggota 3): Implementasikan pengajuan & verifikasi klaim sesuai docs/API_SPEC.md.
 */
class ClaimController extends BaseApiController
{
    public function index(int $reportId): ResponseInterface
    {
        return $this->respondError("TODO(Anggota 3): Implement GET /api/reports/$reportId/claims", [], 501);
    }

    public function create(int $reportId): ResponseInterface
    {
        return $this->respondError("TODO(Anggota 3): Implement POST /api/reports/$reportId/claims", [], 501);
    }

    public function update(int $claimId): ResponseInterface
    {
        return $this->respondError("TODO(Anggota 3): Implement PUT /api/claims/$claimId", [], 501);
    }
}
