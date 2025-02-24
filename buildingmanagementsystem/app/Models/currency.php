<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class currency extends Model
{
    use HasFactory;
    protected $primaryKey = 'currency_id';
    protected $table = 'currencies';
    protected $fillable = [
    'currency_symbole',
    'currency_name',
    'currency_separator',
    'currency_position',
    'currency_decimal'
    ];

}
