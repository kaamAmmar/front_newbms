<?php

namespace App\Models;
use App\Models\User;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class Fund extends Model

{   use HasFactory;
    protected $fillable = ['fund_id', 'building_id', 'owner_id', 'periode_code', 'fund_date','fund_amount','fund_purpose']; 
    protected $with=['users'];
    public function users()
    {
        return $this->belongsTo(User::class,'owner_id');
    }
    
}
