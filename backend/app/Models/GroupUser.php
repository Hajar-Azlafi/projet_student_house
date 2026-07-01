<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\Pivot;

class GroupUser extends Pivot
{
    protected $table = 'group_user';

    protected $fillable = [
        'group_id',
        'user_id',
        'role',
        'last_read_at', 
    ];

    protected $casts = [
        'last_read_at' => 'datetime', 
    ];
}