<?php

namespace App\Http\Controllers;

use App\Models\fund;
use App\Models\Periode;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class FundController extends Controller
{
    public function addFund(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'building_id' => 'required',
            'period_id' => 'required',
            'owner_id' => 'required',
            'fund_date' => 'required',
            'fund_purpose' =>'required',
            'fund_amount' =>'required',

        ]);
        if ($validator->fails()) {
            return response()->json([
                'status' => 422,
                'errors' => "All Fields Are required !",
            ]);
        } else {
            $fund = new bill();
            $fund ->building_id = $request->input('building_id');
            $fund ->period_id = $request->input('period_id');
            $fund ->owner_id = $request->input('owner_id');
            $fund->fund_amount = $request->input('fund_amount');
            $fund->fund_purpose = $request->input('fund_purpose');
            $fund->fund_date = date('Y-m-d', strtotime($request->input('fund_date')));
      
            if($fund->save()){
            return response()->json([
                'status' => 200,
                'message' => "Fund Added Successfully"

            ]);
        }
        }
    }

    function getFunds(Request $request){

        $code=$request->query('code');
        $funds=fund::where('periode_code',$code)
        ->get();
        foreach($funds as $value){
           $value->periode_code=Periode::select('periode_libelle')->where('periode_code',$value->periode_code)->first();
        }
        return response()->json([
            "data" =>$funds
        ]); 
        
        
    }
    
}

