<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Visitor extends Model
{
    use HasFactory;
    protected $primaryKey = 'id';

    protected $dates = ['visit_issue_date'];
    
    protected $with = ['unites'];
    public function unites()
    {
        return $this->belongsTo(Unite::class, 'unit_id', 'unit_id');
    }
}
