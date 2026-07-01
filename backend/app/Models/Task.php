<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Task extends Model
{
    use HasFactory;

    // champs autorisés à être remplis
   protected $fillable = [
    'user_id', 
    'title', 
    'priority', 
    'due_date', 
    'status' //  Ajoute ceci
];
}