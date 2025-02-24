<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class complain extends Model
{
    use HasFactory;
    protected $primaryKey = 'compl_id';

    protected $table = 'complains';
    protected $fillable = ['compl_name',
                            'compl_email',
                            'compl_title',
                            'compl_description',
                            'compl_solution',
                            'compl_date',
                            'compl_phone',
                            'compl_job_status',
                            'compl_assigned_to',
                            'compl_complainBy'    
                                ];

    protected $casts = [
        'compl_pictures' => 'array'
    ];


    protected $dates = ['compl_date'];
    protected $with = ['users', 'buildings'];
    public function users()
    {
        return $this->belongsTo(User::class, 'user_id', 'user_id');
    }
    public function buildings()
    {
        return $this->belongsTo(building::class, 'building_id', 'building_id');
    }
 
}
