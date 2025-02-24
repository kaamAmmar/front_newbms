<?php

namespace App\Http\Controllers;

use App\Models\currency;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;


class CurrencyController extends Controller
{
    public function addCurrency(Request $request){
        $currency = new currency();
        $currency->currency_symbole = $request->input('currency_symbole');
        $currency->currency_name = $request->input('currency_name');
        $currency->currency_separator = $request->input('currency_separator');
        $currency->currency_position = $request->input('currency_position');
        $currency->currency_decimal = $request->input('currency_decimal');
        $currency->save();

        return response()->json([
            'status' => 200,

        ]);
    }
    public function updateCurrency(Request $request, $currency_id){
        $data = $request->validate([
            'currency_symbole' => '',
            'currency_name' => '',
        ]);
    
        $input = $request->all();
        $currency = currency::findOrFail($currency_id);
        $currency->update($input);
        if($currency->save()){
            return response()->json([
            'message' => 'Currency Updated Successfully!',
            'status' => 200,
        ]);}
        return $currency;
    }
    function listCurrency()
    {
        return currency::all();
    }
    function getCurrency($currency_id)
    {
        $currency = DB::table('currencies')->where('currency_id', $currency_id)->first();
        return $currency;
    }
    function searchCurrency($key)
    {
        return currency::where('symbol', 'Like', "%$key%")
            ->orwhere('currency_name', 'Like', "%$key%")
            ->get();
    }

    public function destroy($id){

         $currency=currency::where('currency_id',$id)->delete();
        return response()->json([
         "status" => 200, 
      ]);
    }
}
