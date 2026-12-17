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

        $raw = $this->getRequestData();
        $data = [
            'report_type'          => trim((string) ($raw['report_type'] ?? '')),
            'title'                => trim((string) ($raw['title'] ?? '')),
            'category'             => trim((string) ($raw['category'] ?? '')),
            'location'             => trim((string) ($raw['location'] ?? '')),
            'description'          => isset($raw['description']) ? trim((string) $raw['description']) : null,
            'event_date'           => trim((string) ($raw['event_date'] ?? '')),
            'ocr_raw_text'         => $raw['ocr_raw_text'] ?? null,
            'extracted_nim'        => trim((string) ($raw['extracted_nim'] ?? '')),
            'extracted_owner_name' => trim((string) ($raw['extracted_owner_name'] ?? '')),
            'keywords'             => trim((string) ($raw['keywords'] ?? '')),
        ];
        $rules = [
            'report_type'          => 'required|in_list[lost,found]',
            'title'                => 'required|min_length[3]|max_length[150]',
            'category'             => 'permit_empty|in_list[identitas,elektronik,buku_dokumen,aksesoris,lainnya]',
            'location'             => 'required|min_length[2]|max_length[150]',
            'description'          => 'permit_empty|max_length[2000]',
            'event_date'           => 'permit_empty|max_length[30]',
            'extracted_nim'        => 'permit_empty|max_length[30]',
            'extracted_owner_name' => 'permit_empty|max_length[100]',
            'keywords'             => 'permit_empty|max_length[255]',
        ];
        $messages = [
            'report_type' => [
                'required' => 'Jenis laporan wajib dipilih.',
                'in_list'  => 'Jenis laporan harus lost atau found.',
            ],
            'title' => [
                'required'   => 'Judul barang wajib diisi.',
                'min_length' => 'Judul barang minimal 3 karakter.',
                'max_length' => 'Judul barang maksimal 150 karakter.',
            ],
            'category' => [
                'in_list' => 'Kategori barang tidak valid.',
            ],
            'location' => [
                'required'   => 'Lokasi wajib diisi.',
                'min_length' => 'Lokasi minimal 2 karakter.',
                'max_length' => 'Lokasi maksimal 150 karakter.',
            ],
            'description' => [
                'max_length' => 'Deskripsi maksimal 2000 karakter.',
            ],
            'extracted_nim' => [
                'max_length' => 'NIM maksimal 30 karakter.',
            ],
            'extracted_owner_name' => [
                'max_length' => 'Nama pemilik maksimal 100 karakter.',
            ],
            'keywords' => [
                'max_length' => 'Kata kunci maksimal 255 karakter.',
            ],
        ];

        $validation = service('validation');
        $validation->setRules($rules, $messages);
        if (! $validation->run($data)) {
            return $this->respondError('Validasi laporan gagal.', $validation->getErrors(), 422);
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
    // ANGGOTA 3: READ, UPDATE, DELETE & AUTO-MATCHING
    // =========================================================================

    /**
     * Menampilkan daftar laporan dengan filter dan pagination.
     * Endpoint: GET /api/reports
     */
    public function index(): ResponseInterface
    {
        $type = trim((string) $this->request->getGet('type'));
        $category = trim((string) $this->request->getGet('category'));
        $status = trim((string) $this->request->getGet('status'));
        $query = trim((string) $this->request->getGet('q'));
        $page = max(1, (int) ($this->request->getGet('page') ?? 1));
        $perPage = min(50, max(1, (int) ($this->request->getGet('per_page') ?? 20)));

        $publicColumns = 'r.id, r.user_id, r.report_type, r.title, r.category, r.description, '
            . 'r.location, r.event_date, r.image_url, r.status, r.created_at, r.updated_at';
        $builder = db_connect()->table('reports r')
            ->select($publicColumns . ', u.name AS reporter_name')
            ->join('users u', 'u.id = r.user_id', 'left');
        $countBuilder = db_connect()->table('reports r');

        if (in_array($type, ['lost', 'found'], true)) {
            $builder->where('r.report_type', $type);
            $countBuilder->where('r.report_type', $type);
        }

        $allowedCategories = ['identitas', 'elektronik', 'buku_dokumen', 'aksesoris', 'lainnya'];
        if (in_array($category, $allowedCategories, true)) {
            $builder->where('r.category', $category);
            $countBuilder->where('r.category', $category);
        }

        $allowedStatuses = ['open', 'matched', 'claimed', 'closed'];
        if (in_array($status, $allowedStatuses, true)) {
            $builder->where('r.status', $status);
            $countBuilder->where('r.status', $status);
        }

        if ($query !== '') {
            $search = static function ($target) use ($query): void {
                $target->groupStart()
                    ->like('r.title', $query)
                    ->orLike('r.description', $query)
                    ->orLike('r.location', $query)
                    ->orLike('r.extracted_nim', $query)
                    ->orLike('r.extracted_owner_name', $query)
                    ->orLike('r.keywords', $query)
                    ->groupEnd();
            };
            $search($builder);
            $search($countBuilder);
        }

        $total = (int) $countBuilder->countAllResults();
        $rows = $builder
            ->orderBy('r.created_at', 'DESC')
            ->orderBy('r.id', 'DESC')
            ->get($perPage, ($page - 1) * $perPage)
            ->getResultArray();

        return $this->respondSuccess(
            $rows,
            'Daftar laporan berhasil dimuat.',
            200,
            [
                'page'       => $page,
                'per_page'   => $perPage,
                'total'      => $total,
                'total_pages' => $total === 0 ? 0 : (int) ceil($total / $perPage),
            ]
        );
    }

    /** Endpoint: GET /api/reports/{id}. */
    public function show(int $id): ResponseInterface
    {
        $report = $this->findReportWithReporter($id);
        if ($report === null) {
            return $this->respondError('Laporan tidak ditemukan.', [], 404);
        }

        $user = $this->getAuthenticatedUser();
        if ($user === null || ! $this->canManageReport($user, $report)) {
            $report = $this->sanitizePublicReport($report);
        }

        if ($user !== null) {
            $myClaim = (new \App\Models\ClaimModel())
                ->where('report_id', $id)
                ->where('claimer_id', $user['id'])
                ->orderBy('id', 'DESC')
                ->first();
            $report['my_claim_status'] = $myClaim['status'] ?? null;
        }

        return $this->respondSuccess($report, 'Detail laporan berhasil dimuat.');
    }

    /** Endpoint: PUT /api/reports/{id}. */
    public function update(int $id): ResponseInterface
    {
        $user = $this->getAuthenticatedUser();
        if ($user === null) {
            return $this->respondError('Silakan login terlebih dahulu.', [], 401);
        }

        $model = new ReportModel();
        $report = $model->find($id);
        if ($report === null) {
            return $this->respondError('Laporan tidak ditemukan.', [], 404);
        }
        if (! $this->isReportOwner($user, $report)) {
            return $this->respondError('Hanya pembuat laporan yang dapat mengubah laporan ini.', [], 403);
        }

        $input = $this->getRequestData();
        $allowedFields = [
            'title', 'category', 'description', 'location', 'event_date',
            'status', 'keywords', 'extracted_nim', 'extracted_owner_name',
        ];
        $data = array_intersect_key($input, array_flip($allowedFields));

        if ($data === []) {
            return $this->respondError('Tidak ada data yang dapat diperbarui.', [], 422);
        }

        if (isset($data['title'])) {
            $data['title'] = trim((string) $data['title']);
            $titleLen = mb_strlen($data['title']);
            if ($titleLen < 3 || $titleLen > 150) {
                return $this->respondError('Judul laporan harus 3-150 karakter.', ['title' => 'Judul minimal 3 dan maksimal 150 karakter.'], 422);
            }
        }
        if (isset($data['location'])) {
            $data['location'] = trim((string) $data['location']);
            $locLen = mb_strlen($data['location']);
            if ($locLen < 2 || $locLen > 150) {
                return $this->respondError('Lokasi laporan harus 2-150 karakter.', ['location' => 'Lokasi minimal 2 dan maksimal 150 karakter.'], 422);
            }
        }
        if (array_key_exists('description', $data)) {
            $desc = $data['description'] === null ? '' : trim((string) $data['description']);
            if (mb_strlen($desc) > 2000) {
                return $this->respondError('Deskripsi maksimal 2000 karakter.', ['description' => 'Deskripsi maksimal 2000 karakter.'], 422);
            }
            $data['description'] = $desc === '' ? null : $desc;
        }
        if (isset($data['category']) && ! in_array($data['category'], ['identitas', 'elektronik', 'buku_dokumen', 'aksesoris', 'lainnya'], true)) {
            return $this->respondError('Kategori laporan tidak valid.', ['category' => 'Pilih kategori yang tersedia.'], 422);
        }
        if (isset($data['status']) && ! in_array($data['status'], ['open', 'matched', 'claimed', 'closed'], true)) {
            return $this->respondError('Status laporan tidak valid.', ['status' => 'Status yang diperbolehkan: open, matched, claimed, closed.'], 422);
        }

        $model->update($id, $data);
        return $this->respondSuccess($this->findReportWithReporter($id), 'Laporan berhasil diperbarui.');
    }

    /** Endpoint: DELETE /api/reports/{id}. */
    public function delete(int $id): ResponseInterface
    {
        $user = $this->getAuthenticatedUser();
        if ($user === null) {
            return $this->respondError('Silakan login terlebih dahulu.', [], 401);
        }

        $model = new ReportModel();
        $report = $model->find($id);
        if ($report === null) {
            return $this->respondError('Laporan tidak ditemukan.', [], 404);
        }
        if (! $this->isReportOwner($user, $report)) {
            return $this->respondError('Hanya pembuat laporan yang dapat menghapus laporan ini.', [], 403);
        }

        $model->delete($id);
        return $this->respondSuccess(['id' => $id], 'Laporan berhasil dihapus.');
    }

    /** Endpoint: GET /api/reports/{id}/matches. */
    public function matches(int $id): ResponseInterface
    {
        $report = (new ReportModel())->find($id);
        if ($report === null) {
            return $this->respondError('Laporan tidak ditemukan.', [], 404);
        }

        $matches = array_map(
            fn (array $candidate): array => $this->sanitizePublicReport($candidate),
            $this->findMatchesForReport($report)
        );
        return $this->respondSuccess($matches, 'Kandidat kecocokan berhasil dimuat.');
    }

    /**
     * Endpoint: GET /api/matches/check.
     * Mengembalikan kandidat barang temuan untuk seluruh laporan kehilangan milik user aktif.
     */
    public function checkMatches(): ResponseInterface
    {
        $user = $this->getAuthenticatedUser();
        if ($user === null) {
            return $this->respondError('Silakan login terlebih dahulu.', [], 401);
        }

        $lostReports = (new ReportModel())
            ->where('user_id', $user['id'])
            ->where('report_type', 'lost')
            ->whereIn('status', ['open', 'matched'])
            ->findAll();

        $results = [];
        foreach ($lostReports as $lostReport) {
            $candidates = $this->findMatchesForReport($lostReport);
            if ($candidates !== []) {
                $results[] = [
                    'lost_report' => $this->sanitizePublicReport($lostReport),
                    'matches'     => array_map(
                        fn (array $candidate): array => $this->sanitizePublicReport($candidate),
                        $candidates
                    ),
                ];
            }
        }

        return $this->respondSuccess($results, 'Pemeriksaan kecocokan selesai.');
    }

    /** Cari laporan dengan tipe berlawanan dan urutkan berdasarkan skor sederhana. */
    protected function findMatchesForReport(array $report): array
    {
        $oppositeType = $report['report_type'] === 'lost' ? 'found' : 'lost';
        $candidates = (new ReportModel())
            ->where('report_type', $oppositeType)
            ->whereIn('status', ['open', 'matched'])
            ->where('id !=', $report['id'])
            ->findAll();

        $ranked = [];
        foreach ($candidates as $candidate) {
            $score = $this->calculateMatchScore($report, $candidate);
            if ($score <= 0) {
                continue;
            }

            $candidate['match_score'] = $score;
            $ranked[] = $candidate;
        }

        usort($ranked, static fn (array $a, array $b): int => $b['match_score'] <=> $a['match_score']);
        return array_slice($ranked, 0, 10);
    }

    /**
     * Skor heuristik untuk membantu pencarian kandidat, bukan keputusan final klaim.
     * NIM exact diberi bobot besar; kesamaan kategori, nama, kata kunci, dan lokasi
     * menjadi sinyal tambahan.
     */
    protected function calculateMatchScore(array $source, array $candidate): int
    {
        $score = 0;

        $sourceNim = trim((string) ($source['extracted_nim'] ?? ''));
        $candidateNim = trim((string) ($candidate['extracted_nim'] ?? ''));
        if ($sourceNim !== '' && $candidateNim !== '' && $sourceNim === $candidateNim) {
            $score += 70;
        }

        $sourceName = $this->normalizeText((string) ($source['extracted_owner_name'] ?? ''));
        $candidateName = $this->normalizeText((string) ($candidate['extracted_owner_name'] ?? ''));
        if ($sourceName !== '' && $candidateName !== '') {
            if ($sourceName === $candidateName) {
                $score += 20;
            } elseif (str_contains($sourceName, $candidateName) || str_contains($candidateName, $sourceName)) {
                $score += 10;
            }
        }

        if (($source['category'] ?? '') !== '' && $source['category'] === ($candidate['category'] ?? null)) {
            $score += 15;
        }

        $sourceKeywords = $this->tokenize((string) ($source['keywords'] ?? '') . ' ' . (string) ($source['title'] ?? ''));
        $candidateKeywords = $this->tokenize((string) ($candidate['keywords'] ?? '') . ' ' . (string) ($candidate['title'] ?? ''));
        if ($sourceKeywords !== [] && $candidateKeywords !== []) {
            $overlap = count(array_intersect($sourceKeywords, $candidateKeywords));
            $score += min(15, $overlap * 3);
        }

        $sourceLocation = $this->tokenize((string) ($source['location'] ?? ''));
        $candidateLocation = $this->tokenize((string) ($candidate['location'] ?? ''));
        if ($sourceLocation !== [] && $candidateLocation !== []) {
            $score += min(5, count(array_intersect($sourceLocation, $candidateLocation)) * 2);
        }

        return min(100, $score);
    }

    protected function findReportWithReporter(int $id): ?array
    {
        $row = db_connect()->table('reports r')
            ->select('r.*, u.name AS reporter_name')
            ->join('users u', 'u.id = r.user_id', 'left')
            ->where('r.id', $id)
            ->get()
            ->getRowArray();

        return $row ?: null;
    }

    /** Hilangkan teks OCR dan identitas hasil ekstraksi dari respons publik. */
    protected function sanitizePublicReport(array $report): array
    {
        unset(
            $report['ocr_raw_text'],
            $report['extracted_nim'],
            $report['extracted_owner_name'],
            $report['keywords'],
            $report['reporter_phone']
        );
        return $report;
    }

    protected function isReportOwner(array $user, array $report): bool
    {
        return (int) $user['id'] === (int) $report['user_id'];
    }

    protected function canManageReport(array $user, array $report): bool
    {
        return ($user['role'] ?? '') === 'admin' || $this->isReportOwner($user, $report);
    }

    protected function normalizeText(string $value): string
    {
        return mb_strtolower(trim($value));
    }

    /** @return list<string> */
    protected function tokenize(string $value): array
    {
        $value = mb_strtolower($value);
        $parts = preg_split('/[^\p{L}\p{N}]+/u', $value, -1, PREG_SPLIT_NO_EMPTY) ?: [];
        return array_values(array_unique(array_filter($parts, static fn (string $part): bool => mb_strlen($part) > 1)));
    }
}
