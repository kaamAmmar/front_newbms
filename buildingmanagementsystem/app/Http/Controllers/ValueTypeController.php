<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ValueTypeController extends Controller
{
    public function getTypes($code){
        $types=DB::table('value_type')
        ->where('type_code',$code)
        ->get(['valtype_id','valtype_value','valtype_lib']);
        return response()->json([
             $types
             
        ]); 
    }
}
