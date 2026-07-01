<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Statistic extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'tasks_completed',
        'study_minutes',
        'messages_sent',
        'extra'
    ];
    // 'extra' est un JSON
    protected $casts = [
        'extra' => 'array',
    ];
}