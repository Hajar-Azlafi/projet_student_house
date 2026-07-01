<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Planning extends Model
{
    // Autorise Laravel à remplir ces colonnes 
    protected $fillable = ['user_id', 'title', 'date', 'start_at', 'end_at'];
    public $timestamps = false;
}