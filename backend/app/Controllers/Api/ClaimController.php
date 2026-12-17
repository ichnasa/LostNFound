<?php

namespace App\Controllers\Api;

use App\Models\ClaimModel;
use App\Models\ReportModel;
use CodeIgniter\HTTP\ResponseInterface;

/** Pengajuan dan verifikasi klaim barang. */
class ClaimController extends BaseApiController
{
    /** Endpoint: GET /api/reports/{reportId}/claims. */
    public function index(int $reportId): ResponseInterface
    {
        $user = $this->getAuthenticatedUser();
        if ($user === null) {
            return $this->respondError('Silakan login terlebih dahulu.', [], 401);
        }

        $report = (new ReportModel())->find($reportId);
        if ($report === null) {
            return $this->respondError('Laporan tidak ditemukan.', [], 404);
        }
        if (! $this->canManageReport($user, $report)) {
            return $this->respondError('Hanya pemilik laporan atau admin yang dapat melihat daftar klaim.', [], 403);
        }

        $claims = db_connect()->table('claims c')
            ->select('c.*, u.name AS claimer_name, u.nim AS claimer_nim, u.phone AS claimer_phone')
            ->join('users u', 'u.id = c.claimer_id', 'left')
            ->where('c.report_id', $reportId)
            ->orderBy('c.created_at', 'DESC')
            ->get()
            ->getResultArray();

        return $this->respondSuccess($claims, 'Daftar klaim berhasil dimuat.');
    }

    /** Endpoint: POST /api/reports/{reportId}/claims. */
    public function create(int $reportId): ResponseInterface
    {
        $user = $this->getAuthenticatedUser();
        if ($user === null) {
            return $this->respondError('Silakan login terlebih dahulu.', [], 401);
        }

        $report = (new ReportModel())->find($reportId);
        if ($report === null) {
            return $this->respondError('Laporan tidak ditemukan.', [], 404);
        }
        if (($report['report_type'] ?? '') !== 'found') {
            return $this->respondError('Klaim hanya dapat diajukan untuk barang yang ditemukan.', [], 422);
        }
        if ((int) $report['user_id'] === (int) $user['id']) {
            return $this->respondError('Anda tidak dapat mengklaim laporan milik sendiri.', [], 403);
        }
        if (! in_array($report['status'], ['open', 'matched'], true)) {
            return $this->respondError('Laporan ini sudah tidak menerima klaim.', [], 409);
        }

        $input = $this->getRequestData();
        $proof = trim((string) ($input['proof_description'] ?? ''));
        if ($proof === '') {
            return $this->respondError('Bukti kepemilikan wajib diisi.', ['proof_description' => 'Jelaskan bukti bahwa barang tersebut milik Anda.'], 422);
        }
        if (mb_strlen($proof) < 10) {
            return $this->respondError('Bukti kepemilikan terlalu singkat.', ['proof_description' => 'Masukkan penjelasan minimal 10 karakter.'], 422);
        }
        if (mb_strlen($proof) > 1000) {
            return $this->respondError('Bukti kepemilikan terlalu panjang.', ['proof_description' => 'Penjelasan maksimal 1000 karakter.'], 422);
        }

        $claimModel = new ClaimModel();
        $existing = $claimModel
            ->where('report_id', $reportId)
            ->where('claimer_id', $user['id'])
            ->where('status', 'pending')
            ->first();
        if ($existing !== null) {
            return $this->respondError('Anda sudah memiliki pengajuan klaim yang menunggu verifikasi.', [], 409);
        }

        $claimId = $claimModel->insert([
            'report_id'         => $reportId,
            'claimer_id'        => $user['id'],
            'proof_description' => $proof,
            'status'            => 'pending',
        ], true);

        if ($claimId === false) {
            return $this->respondError('Pengajuan klaim gagal disimpan.', [], 500);
        }

        $claim = db_connect()->table('claims c')
            ->select('c.*, u.name AS claimer_name, u.nim AS claimer_nim, u.phone AS claimer_phone')
            ->join('users u', 'u.id = c.claimer_id', 'left')
            ->where('c.id', $claimId)
            ->get()
            ->getRowArray();

        return $this->respondSuccess($claim, 'Pengajuan klaim berhasil dikirim.', 201);
    }

    /** Endpoint: PUT /api/claims/{claimId}. */
    public function update(int $claimId): ResponseInterface
    {
        $user = $this->getAuthenticatedUser();
        if ($user === null) {
            return $this->respondError('Silakan login terlebih dahulu.', [], 401);
        }

        $claimModel = new ClaimModel();
        $claim = $claimModel->find($claimId);
        if ($claim === null) {
            return $this->respondError('Pengajuan klaim tidak ditemukan.', [], 404);
        }

        $report = (new ReportModel())->find((int) $claim['report_id']);
        if ($report === null) {
            return $this->respondError('Laporan terkait tidak ditemukan.', [], 404);
        }
        if (! $this->canManageReport($user, $report)) {
            return $this->respondError('Hanya pemilik laporan atau admin yang dapat memverifikasi klaim.', [], 403);
        }

        $input = $this->getRequestData();
        $status = (string) ($input['status'] ?? '');
        if (! in_array($status, ['approved', 'rejected'], true)) {
            return $this->respondError('Status verifikasi tidak valid.', ['status' => 'Gunakan approved atau rejected.'], 422);
        }
        if ($claim['status'] !== 'pending') {
            return $this->respondError('Klaim ini sudah pernah diverifikasi.', [], 409);
        }
        if ($status === 'approved' && ! in_array($report['status'], ['open', 'matched'], true)) {
            return $this->respondError('Laporan sudah tidak dapat menerima persetujuan klaim.', [], 409);
        }

        $db = db_connect();
        $db->transBegin();
        $claimModel->update($claimId, [
            'status'      => $status,
            'verified_by' => $user['id'],
        ]);

        if ($status === 'approved') {
            (new ReportModel())->update($report['id'], ['status' => 'claimed']);
        }

        if ($db->transStatus() === false) {
            $db->transRollback();
            return $this->respondError('Verifikasi klaim gagal disimpan.', [], 500);
        }
        $db->transCommit();

        $updated = $claimModel->find($claimId);
        return $this->respondSuccess($updated, $status === 'approved'
            ? 'Klaim berhasil disetujui dan status laporan diperbarui.'
            : 'Klaim berhasil ditolak.');
    }

    protected function canManageReport(array $user, array $report): bool
    {
        return ($user['role'] ?? '') === 'admin' || (int) $user['id'] === (int) $report['user_id'];
    }
}
