<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Rent extends Model
{
    use HasFactory;
    protected $primaryKey = 'rent_id';
    protected $with = ['contrats'];
    public function contrats()
    {
        return $this->belongsTo(contrat::class, 'contrat_id', 'contrat_id');
    }
}
