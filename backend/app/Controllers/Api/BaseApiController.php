<?php

namespace App\Controllers\Api;

use App\Controllers\BaseController;
use App\Models\UserModel;
use CodeIgniter\HTTP\ResponseInterface;

class BaseApiController extends BaseController
{
    protected function respondSuccess(
        mixed $data = null,
        string $message = 'Operasi berhasil',
        int $statusCode = 200,
        ?array $meta = null
    ): ResponseInterface {
        $payload = [
            'success' => true,
            'message' => $message,
            'data'    => $data,
        ];
        if ($meta !== null) {
            $payload['meta'] = $meta;
        }

        return $this->response->setStatusCode($statusCode)->setJSON($payload);
    }

    protected function respondError(
        string $message = 'Terjadi kesalahan',
        array $errors = [],
        int $statusCode = 400
    ): ResponseInterface {
        $payload = [
            'success' => false,
            'message' => $message,
        ];
        if ($errors !== []) {
            $payload['errors'] = $errors;
        }

        return $this->response->setStatusCode($statusCode)->setJSON($payload);
    }

    /**
     * Mengambil input dari multipart/form-data, urlencoded, atau JSON body.
     */
    protected function getRequestData(): array
    {
        $post = $this->request->getPost();
        if (is_array($post) && $post !== []) {
            return $post;
        }

        $contentType = $this->request->getHeaderLine('Content-Type');
        if (str_contains(strtolower($contentType), 'application/json')) {
            $json = $this->request->getJSON(true);
            if (is_array($json)) {
                return $json;
            }
        }

        $raw = $this->request->getRawInput();
        return is_array($raw) ? $raw : [];
    }

    protected function getAuthenticatedUser(): ?array
    {
        $authHeader = $this->request->getHeaderLine('Authorization');
        if (! str_starts_with($authHeader, 'Bearer ')) {
            return null;
        }
        $token = trim(substr($authHeader, 7));
        if ($token === '') {
            return null;
        }

        $userModel = new UserModel();
        return $userModel->where('api_token', $token)->first();
    }

    protected function sanitizeUser(array $user): array
    {
        unset($user['password_hash'], $user['api_token']);
        return $user;
    }
}
