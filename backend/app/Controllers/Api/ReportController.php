<?php

namespace App\Controllers\Api;

use App\Models\ReportModel;
use CodeIgniter\HTTP\ResponseInterface;

class ReportController extends BaseApiController
{
    // =========================================================================
    // ANGGOTA 2: CREATE & UPLOAD FOTO HASIL ML KIT
    // =========================================================================

    public function create(): ResponseInterface
    {
        $user = $this->getAuthenticatedUser();
        if (! $user) {
            return $this->respondError('Tidak terotorisasi. Silakan login terlebih dahulu.', [], 401);
        }

        $data = $this->getRequestData();
        $rules = [
            'report_type' => 'required|in_list[lost,found]',
            'title'       => 'required|min_length[3]|max_length[150]',
            'category'    => 'permit_empty|in_list[identitas,elektronik,buku_dokumen,aksesoris,lainnya]',
            'location'    => 'required|min_length[2]|max_length[150]',
            'event_date'  => 'permit_empty|max_length[30]',
        ];

        $validation = service('validation');
        $validation->setRules($rules);
        if (! $validation->run($data)) {
            return $this->respondError('Validasi laporan gagal', $validation->getErrors(), 400);
        }

        $uploadResult = $this->handleImageUpload();
        if ($uploadResult['error'] !== null) {
            return $this->respondError($uploadResult['error'], ['image' => $uploadResult['error']], 400);
        }

        $extractedNim = ! empty($data['extracted_nim']) ? trim((string) $data['extracted_nim']) : null;
        $extractedOwner = ! empty($data['extracted_owner_name']) ? trim((string) $data['extracted_owner_name']) : null;
        $keywords = ! empty($data['keywords']) ? strtolower(trim((string) $data['keywords'])) : null;

        $reportModel = new ReportModel();
        $insertData = [
            'user_id'              => $user['id'],
            'report_type'          => $data['report_type'],
            'title'                => trim((string) $data['title']),
            'category'             => ! empty($data['category']) ? $data['category'] : 'lainnya',
            'description'          => $data['description'] ?? null,
            'location'             => trim((string) $data['location']),
            'event_date'           => ! empty($data['event_date']) ? $data['event_date'] : date('Y-m-d H:i:s'),
            'image_url'            => $uploadResult['path'],
            'ocr_raw_text'         => $data['ocr_raw_text'] ?? null,
            'extracted_nim'        => $extractedNim,
            'extracted_owner_name' => $extractedOwner,
            'keywords'             => $keywords,
            'status'               => 'open',
        ];

        $reportId = $reportModel->insert($insertData);
        $created = $reportModel->find($reportId);

        $matchCount = 0;
        if ($extractedNim !== null && $extractedNim !== '') {
            $oppositeType = $data['report_type'] === 'lost' ? 'found' : 'lost';
            $matchCount = $reportModel
                ->where('report_type', $oppositeType)
                ->where('extracted_nim', $extractedNim)
                ->whereIn('status', ['open', 'matched'])
                ->countAllResults();

            if ($matchCount > 0) {
                $reportModel->update($reportId, ['status' => 'matched']);
                $created['status'] = 'matched';
            }
        }
        $created['matched_candidates_count'] = $matchCount;

        return $this->respondSuccess($created, 'Laporan berhasil dibuat', 201);
    }

    /**
     * Memvalidasi dan menyimpan foto upload ke public/uploads/reports/.
     *
     * @return array{path: ?string, error: ?string}
     */
    private function handleImageUpload(): array
    {
        $file = $this->request->getFile('image');
        if (! $file || $file->getError() === UPLOAD_ERR_NO_FILE) {
            return ['path' => null, 'error' => null];
        }

        if (! $file->isValid() || $file->hasMoved()) {
            return ['path' => null, 'error' => 'File gambar tidak valid atau gagal diunggah'];
        }

        $ext = strtolower($file->guessExtension() ?: $file->getClientExtension());
        if (! in_array($ext, ['jpg', 'jpeg', 'png', 'webp'], true)) {
            return ['path' => null, 'error' => 'Format gambar harus JPG, PNG, atau WEBP'];
        }

        if ($file->getSizeByUnit('mb') > 5) {
            return ['path' => null, 'error' => 'Ukuran gambar maksimal 5 MB'];
        }

        $uploadDir = FCPATH . 'uploads/reports';
        if (! is_dir($uploadDir)) {
            mkdir($uploadDir, 0775, true);
        }

        $newName = $file->getRandomName();
        $file->move($uploadDir, $newName);

        return ['path' => 'uploads/reports/' . $newName, 'error' => null];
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
