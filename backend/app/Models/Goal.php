<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

 class Goal extends Model {
     protected $fillable = [
         'user_id','title','object_type','xp_value',
         'frequency','status','progress','deadline','completed_at',
     ];
     protected $casts = [
         'deadline'     => 'date',
         'completed_at' => 'datetime',
     ];
 }