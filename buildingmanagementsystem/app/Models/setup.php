<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class setup extends Model
{
    use HasFactory;
    protected $primaryKey = 'setup_id';
   // protected $foreignKey = 'user_id';
    protected $fillable = [
                        'currency_id',
                        'currency_separator',
                        'currency_decimal',
                        'currency_position'
    
                            ];

    protected $with =['currencies'];
    public function currencies()
    {
        return $this->belongsTo(currency::class, 'currency_id', 'currency_id');
    }
/**
 * Find a model by its primary key or throw an exception.
 *
 * @param  mixed  $id
 * @param  array  $columns
 */
public function findOrFail($id, $columns = ['user_id']){

}

}
