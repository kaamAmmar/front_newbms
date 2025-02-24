<?php

namespace App\Http\Controllers;
use App\Models\Rent;

use App\Models\contrat;
use App\Models\Periode;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class RentController extends Controller
{

    public function index()
    {
        $rents=Rent::all(); 
         return response()->json([
            "data" => $rents
         ]); 
    }
    public function create(Request $request)
    {   
          //$request->all();
          $contrats = $request->input();
          foreach ($contrats as $objectData) {
            $date=Periode::
            select('periode_enddate','periode_startdate')
            ->where('periode_code',$objectData['periode_code'])
            ->first();
            $info=contrat::select('contrat_fixed_charge','contrat_rent_per_perid','contrat_code')
            ->where('contrat_id',$objectData['contrat_id'])
            ->first();
            $rent=new Rent;   
            $rent->contrat_id = $objectData['contrat_id'];
            $rent->period_code = $objectData['periode_code'];
            $rent->contrat_code = $info->contrat_code;
            $rent->rent_per_period=$info->contrat_rent_per_perid;
            $rent->rent_fixed_charge=$info->contrat_fixed_charge;
            $rent->rent_status = 0;
            $rent->rent_start_period=$date->periode_startdate;
            $rent->rent_end_period=$date->periode_enddate;
          $rent->rent_total_per_period=$rent->rent_per_period+$rent->rent_fixed_charge;
          $rent->save();
          }
        return response()->json([
            'satus'=>201
        ]);
         
    }

    public function update(Request $request,$rent_id)
    {  
        $status=$request->input("rent_status");
        $rent_per_period=$request->input("rent_per_period");
        $rent=Rent::findOrFail($rent_id);
        $rent->rent_status=$status;
        $rent->rent_per_period=$rent_per_period;
        $rent->rent_total_per_period= $rent->rent_fixed_charge+$rent_per_period;
        $rent->update();
        return response()->json([
            "status" => 200, 
            "msg" => "rent updated sucessfuly", 
        ]);
    }
    public function destroy($id)
    {   
        $rent=Rent::where('rent_id',$id)->delete();

         return response()->json([
            "status" => 200,
            "msg"=>"rent deleted sucessfuly"
         ]); 
    }

    public function getRentById($id){
        $rent = Rent::where('rent_id', $id)->first();
    return $rent;
    }

};

