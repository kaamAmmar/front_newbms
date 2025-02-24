<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class status extends Model
{
    use HasFactory;
    protected $primaryKey = 'status_id';
    protected $table = 'statuses';
    protected $fillable = ['compl_status',
                                ];

    protected $with = ['users', 'complains'];
    public function users()
    {
        return $this->belongsTo(User::class, 'user_id', 'user_id');
    }
    public function complains()
    {
        return $this->belongsTo(complain::class, 'complain_id', 'compl_id');
    }
 
 
 
}
