<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class chat extends Model
{
    use HasFactory;
    protected $table = 'chats';
    protected $primaryKey = 'id';
 

    protected $fillable = [
                            'message',
                            'time',
                            'senderId',
                            'userId'
                              
                                ];
        protected $with = ['users'];
        public function users()
        {
            return $this->belongsTo(User::class, 'senderId', 'user_id');
        }
                 
}
