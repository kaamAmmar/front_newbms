<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class setting extends Model
{
    use HasFactory;
    protected $primaryKey = 'id';
    protected $with = ['currencies'];
    public function currencies()
    {
        return $this->belongsTo(currency::class, 'currency_id', 'currency_id');
    }
}
