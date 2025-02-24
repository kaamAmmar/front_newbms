<?php

namespace App\Http\Controllers;

use App\Models\setup;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class SetupController extends Controller
{
    public function addCurrencySetup(Request $request){
        $setup = new setup();
        $setup->currency_id = $request->input('currency_id');
        $setup->user_id = $request->input('user_id');
        $setup->currency_separator = $request->input('currency_separator');
        $setup->currency_position = $request->input('currency_position');
        $setup->currency_decimal = $request->input('currency_decimal');
        $setup->save();
        return response()->json([
            'status' => 200,

        ]);
        
    }
    function getSetup($user_id)
    {
        $setup = DB::table('setups')->where('user_id', $user_id)->first();
        return $setup;
    }
    function updateCurrencySetup(Request $request,$user_id){
        $data = $request->validate([
            'currency_id' => '',
            'currency_separator' => '',
            'currency_position' => '',
            'currency_decimal' => '',
        ]);
    
        $input = $request->all();
        $setup = setup::where('user_id', $user_id)->firstOrFail();
                $setup->update($input);
        if($setup->save()){
    
          return response()->json([
            'message' => 'Successfully updated Currency Setup!',
            'status' => 200,
        ]);}
        return $setup;
    }
    function listSetup()
    {
        {
            return setup::all();

       }
    }
    }
    

