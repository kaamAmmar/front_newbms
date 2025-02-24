<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class menu extends Model
{
    use HasFactory;
    
  public function children() {
    return $this->hasMany(Menu::class, 'menu_parentid', 'menu_id');
    }
                    

}
