<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class contrat extends Model
{
    use HasFactory;
    protected $dates = ['contract_date'];
    protected $with = ['users', 'unites', 'tenants'];
    public function users()
    {
        return $this->belongsTo(User::class, 'user_id', 'user_id');
    }
    public function unites()
    {
        return $this->belongsTo(Unite::class, 'unit_id', 'unit_id');
    }
    
    public function tenants()
    {
        return $this->belongsTo(User::class, 'tenant_id', 'user_id');
    }

}
