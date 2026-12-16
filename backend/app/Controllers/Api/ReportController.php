<?php

namespace App\Controllers\Api;

use CodeIgniter\HTTP\ResponseInterface;

class ReportController extends BaseApiController
{
    // =========================================================================
    // TODO(Anggota 2): CREATE & UPLOAD FOTO HASIL ML KIT
    // =========================================================================

    public function create(): ResponseInterface
    {
        // Gunakan $this->getAuthenticatedUser(), $this->getRequestData(),
        // validasi input, simpan upload ke FCPATH . 'uploads/reports', dan simpan ke ReportModel.
        return $this->respondError('TODO(Anggota 2): Implement POST /api/reports', [], 501);
    }

    // =========================================================================
    // TODO(Anggota 3): READ, UPDATE, DELETE & AUTO-MATCHING
    // =========================================================================

    public function index(): ResponseInterface
    {
        return $this->respondError('TODO(Anggota 3): Implement GET /api/reports', [], 501);
    }

    public function show(int $id): ResponseInterface
    {
        return $this->respondError("TODO(Anggota 3): Implement GET /api/reports/$id", [], 501);
    }

    public function update(int $id): ResponseInterface
    {
        return $this->respondError("TODO(Anggota 3): Implement PUT /api/reports/$id", [], 501);
    }

    public function delete(int $id): ResponseInterface
    {
        return $this->respondError("TODO(Anggota 3): Implement DELETE /api/reports/$id", [], 501);
    }

    public function matches(int $id): ResponseInterface
    {
        return $this->respondError("TODO(Anggota 3): Implement GET /api/reports/$id/matches", [], 501);
    }

    public function checkMatches(): ResponseInterface
    {
        return $this->respondError('TODO(Anggota 3): Implement GET /api/matches/check', [], 501);
    }
}
