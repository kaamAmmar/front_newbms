<?php

namespace App\Models;

use Laravel\Sanctum\HasApiTokens;
use Illuminate\Notifications\Notifiable;
use Illuminate\Contracts\Auth\MustVerifyEmail;
use CloudinaryLabs\CloudinaryLaravel\MediaAlly;
use App\Notifications\ResetPasswordNotification;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use App\Models\ResetPasswordNotification as ModelsResetPasswordNotification;


class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable, MediaAlly;
    protected $primaryKey = 'user_id';
    protected $guarded=[];
   /**
    * The attributes that should be cast to native types.
    *
    * @var array
    */
   protected $casts = [
       'email_verified_at' => 'datetime',
       'unit_pictures' => 'array' 
   ];

   protected $hidden = [
    'password',
    'remember_token',
];
    protected $with = ['buildings'];


    public function sendPasswordResetNotification($token)
    {

       $url = 'http://localhost:3000/pages/reset-password-basic?token=' . $token;

       $this->notify(new ResetPasswordNotification($url));
   }
    public function buildings()
    {
        return $this->belongsTo(building::class, 'building_id', 'building_id');
    }

    
 
 
}
