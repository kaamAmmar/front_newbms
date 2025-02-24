<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class type extends Model
{
    use HasFactory;

    public function units() {
        return $this->hasMany(Unite::class, 'type_id', 'type_id');
    }
    
}
