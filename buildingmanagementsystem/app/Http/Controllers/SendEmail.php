<?php

namespace App\Http\Controllers;

use App\Mail\SendMail;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Mail;

class SendEmail extends Controller
{
    public function sendEmail(Request $request){
       
        $receiver_email=$request->input('receiver_email');
        $details=[
            "receiver_name" => $receiver_name=$request->input('receiver_name'),
            "receiver_email"=> $receiver_email=$request->input('receiver_email'),
            "sender_name"=> $sender_name=$request->input('sender_name'), 
            "sender_desc"=>  $sender_desc=$request->input('sender_desc'),
            "subject" => $subject=$request->input('subject'),
            "message" => $message=$request->input('message'),
        ];
        Mail::to($receiver_email)->send(new SendMail($details));
        return response()->json([
            "data"  =>  $details,
            "status" => 200
        ]); 
    }
}
