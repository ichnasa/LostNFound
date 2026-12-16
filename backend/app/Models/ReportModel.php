<?php

namespace App\Models;

use CodeIgniter\Model;

class ReportModel extends Model
{
    protected $table            = 'reports';
    protected $primaryKey       = 'id';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $useTimestamps    = true;
    protected $allowedFields    = [
        'user_id',
        'report_type',
        'title',
        'category',
        'description',
        'location',
        'event_date',
        'image_url',
        'ocr_raw_text',
        'extracted_nim',
        'extracted_owner_name',
        'keywords',
        'status',
    ];
}
