<?php

namespace App\Http\Controllers;

use App\Models\bill;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

use Illuminate\Support\Facades\DB;

class BillController extends Controller
{
    public function addBill(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'building_id' => 'required',
            'periode_id' => 'required',
            'bank_id' =>'required',
            'bill_type' ,
            'bill_date',
            'bill_details' ,
            'bill_amount',

        ]);
        if ($validator->fails()) {
            return response()->json([
                'status' => 422,
                'errors' => "All Fields Are required !",
            ]);
        } else {
            $bill = new bill();
            $bill ->building_id = $request->input('building_id');
            $bill ->periode_id = $request->input('periode_id');
            $bill->bank_id = $request->input('bank_id');
            $bill ->bill_type = $request->input('bill_type');
            $bill->bill_date = date('Y-m-d', strtotime($request->input('bill_date')));
            $bill->bill_details = $request->input('bill_details');
            $bill->bill_amount = $request->input('bill_amount');


            // $bill->bill_added_date = date('Y-m-d H:m:s', strtotime($request->input('bill_added_date')));
      
            if($bill->save()){
            return response()->json([
                'status' => 200,
                'message' => "Bill Added Successfully"

            ]);
        }
        }
    }
    public function updateBill(Request $request, $bill_id){
        $data = $request->validate([
            'building_id' => '',
            'periode_id' => '',
            'bank_id' =>'',
            'bill_type'  =>'',
            'bill_date'  =>'',
            'bill_details'  =>'',
            'bill_amount' =>'',      
        ]);
    
        $input = $request->all();
        $bill = bill::findOrFail($bill_id);
        $bill->update($input);
        if($bill->save()){
    
          return response()->json([
            'message' => 'Bill updated Successfully!',
            'status' => 200,
        ]);}
        return $bill;
    }

    function deleteBill($id)
    {
   
        $result = bill::where('bill_id', $id)->delete();
        if ($result) {
            return ["result" => "Bill has been deleted"];
        } else {
            return ["result" => "Operation failed"];
        }
    }

    function getBills(){
        $bill=bill::all();
        return $bill;
    }
    function getSum($id){
        $total = DB::table('bills')->where('building_id',$id)
        ->sum(DB::raw('bill_amount'));
        return $total;

    }
    function listBillsBuilding($id)
    {

        return bill::where('building_id',$id)->get();
    }
    function getBill($id){
        
        $bill=bill::where('bill_id', $id)->first();
        return $bill;
    }

}
