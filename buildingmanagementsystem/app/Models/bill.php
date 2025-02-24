<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class bill extends Model
{
    protected $table = 'bills';
    protected $primaryKey = 'bill_id';
    protected $fillable = [ 'building_id',
                            'periode_id',
                            'bank_id' ,
                            'bill_type',
                            'bill_date',
                            'bill_details',
                            'bill_amount',      

                        
                                ];
    use HasFactory;
    // protected $with = ['types'];
    protected $with = ['buildings', 'types', 'banks'  ];
    // public function types()
    // {
    //     return $this->belongsTo(type::class, 'type_id', 'type_id');
    // }
    public function buildings()
    {
        return $this->belongsTo(building::class, 'building_id', 'building_id');
    }
     public function types()
    {
        return $this->belongsTo(type::class, 'periode_id', 'type_id');
    }
    public function banks()
    {
        return $this->belongsTo(bank::class, 'bank_id', 'bank_id');
    }
}
