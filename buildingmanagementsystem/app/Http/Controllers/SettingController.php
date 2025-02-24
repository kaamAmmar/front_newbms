<?php

namespace App\Http\Controllers;

use App\Models\setting;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class SettingController extends Controller
{
    
    public function getCurrenySettings(){  
        $settings = DB::table('settings')->first();
        $currency=DB::table('currencies')
        ->select('currency_symbole','currency_name',
        'currency_separator','currency_position','currency_decimal'
        )
        ->where('currency_id',$settings->currency_id)->first();
        return response()->json([
          "data" =>$currency
        ]);
    }

    public function update(Request $request){

        $settings = DB::table('settings')->first();
        DB::table('settings')->where('id', $settings->id)->update([
            'currency_id' => $request->input('currency_id'),
        ]);
        return response()->json([
            "status" =>200
        ]);
    }


}
