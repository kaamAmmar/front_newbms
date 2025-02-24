<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Floor extends Model
{
    use HasFactory;
    protected $primaryKey = 'floor_id';
    protected $table = 'floors';
    protected $fillable = ['floor_name',
                            'floor_num',
                            'floor_elevator',
                            'floor_area',
                            'floor_added_date',
                           
                                ];

    public function build() {
        return $this->hasMany(Floor::class, 'building_id', 'floor_id');
        }
        protected $with = ['buildings'];
        public function buildings()
        {
            return $this->belongsTo(building::class, 'building_id', 'building_id');
        }
     
}