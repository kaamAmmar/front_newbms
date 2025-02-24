<?php

namespace App\Models;
use App\Models\Unit;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Owner extends Model
{
    use HasFactory;
    protected $table = 'owners';
    protected $fillable = [
        'name',
        'email',
        'password',
        'telephone',
        'cin',
        'presentAdress',
        'permenantAdress',
        'file_path',
        'unit'
    ];
    protected $with = ['units'];
    public function units(){
        return $this->belongsTo(Unit::class, 'unit', 'unit_no');
    }
}
