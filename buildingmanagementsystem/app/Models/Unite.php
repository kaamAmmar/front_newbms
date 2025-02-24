<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Unite extends Model
{
    use HasFactory;
    protected $table = 'unites';
    protected $primaryKey = 'unit_id';
    protected $fillable = [ 'unit_name',
                            'unit_status',
                            'unit_roomnumber',
                            'unit_added_date',
                            'unit_rent_per_month',
                            'building_id',
                            'floor_id',
                            'type_id',
                            'user_id',
                            'unit_pictures',

                        ];
    protected $casts = [
        'unit_pictures' => 'array'
    ];
   protected $with = ['users', 'buildings', 'types', 'floors'];

    public function buildings()
    {
        return $this->belongsTo(building::class, 'building_id', 'building_id');
    }
     public function types()
    {
        return $this->belongsTo(type::class, 'type_id', 'type_id');
    }
    public function users()
    {
        return $this->belongsTo(User::class, 'user_id', 'user_id');
    }
   
    public function floors()
    {
        return $this->belongsTo(Floor::class, 'floor_id', 'floor_id');
    }

}
