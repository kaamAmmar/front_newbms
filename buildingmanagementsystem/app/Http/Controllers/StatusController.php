<?php

namespace App\Http\Controllers;

use App\Models\status;
use Illuminate\Http\Request;

class StatusController extends Controller
{
    function addStatus(Request $request){

    $status = new status();
    $status->compl_status = $request->input('compl_status');
    $status->complain_id = $request->input('complain_id');
    $status->user_id = $request->input('user_id');
   ;

    $status->save();
    return response()->json([
        'status' => 200,
    ]);
}
function listStatus()
{
    return status::all();
}
function countStatus()
{
    return response()->json([
         status::count(),
    ]);
} 

function getStatus($id)
{
    $status = status::where('status_id', $id)->first();
    return $status;
}
   
}
