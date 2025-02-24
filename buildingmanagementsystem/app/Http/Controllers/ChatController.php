<?php

namespace App\Http\Controllers;
use Auth;
use App\Models\chat;
use Illuminate\Support\Facades\DB;
use Illuminate\Http\Request;
use Carbon\Carbon;
use App\Events\MessageSent;

class ChatController extends Controller
{

  

    public function fetchMessages()
    {
        return chat::all();
    }

 
    function addMessage(Request $request){ 
    
        $msg = new chat();

        $msg->message = $request->message;
        $msg->senderId = $request->senderId;
        $msg->userId = $request->userId;
        $msg->time =  Carbon::now();
        $msg->unseenMsgs = 1;
        $msg->save();

        return response()->json([
            'status' => 200,
        ]);
    }
    function listChats($id){
        $types= chat::select('userId','id','message','time', 'senderId')->where('userId', $id)->get();
        $c= chat::all()->where('userId', $id);
        $d=  chat::all()->where('userId', $id);

        foreach ($types as $chats) {
            $chats->chat = chat::select('senderId', 'id')->where('senderId', $chats->senderId)->get(); 
            
            foreach ($chats->chat as $child){ 
                $child->lastMessage = chat::
                select('message', 'time', 'senderId')     
                ->where('senderId', $child->senderId) 
                
                ->get();
            }
        }
        foreach ($c as $chats) {
            $chats->chat = DB::table('chats')->where('senderId', $chats->senderId)->get();
            
      }
        foreach ($d as $chats) {
            $chats->profileUser = chat::all()->where('userId', $chats->userId);    
        }            

                
        return ['chatsContacts' => $types, 'contacts' => $c, 'profileUser' => $d];
  }

  function getChats($id){
    $c= chat::all()->where('id', $id);

    //$types= chat::all()->where('id', $id);
 
    foreach ($c as $q) {
        $q=chat::where('senderId', $q->userId)
        ->where('userId', $q->senderId)->orderBy('id', 'asc')->get();  
        foreach ($q as $a) {
        $a=chat::where('userId', $a->senderId)
        ->where('senderId', $a->userId)->orderBy('id', 'asc')->get();  
     
            
         $finalResult = $a->merge($q);
    
        
         // return ['chat' => $s];
        }
    }
  
    
       // $finalResult = $q->merge($a);  
     
  
  return ['chat' => $finalResult,'contact' => $c];

  }
   //Add the below functions
 

}
