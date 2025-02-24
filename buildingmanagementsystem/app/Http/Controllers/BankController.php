<?php

namespace App\Http\Controllers;

use App\Models\bank;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;



class BankController extends Controller
{
    public function addBank(Request $request){
        $bank = new bank();
        $bank->bank_name = $request->input('bank_name');
        $bank->bank_branch = $request->input('bank_branch');
        $bank->bank_type = $request->input('bank_type');
        $bank->bank_account = $request->input('bank_account');
        $bank->bank_status = $request->input('bank_status');
        $bank->bank_accept_negative = $request->input('bank_accept_negative');
        $bank->bank_check_width = $request->input('bank_check_width');
        $bank->bank_check_height = $request->input('bank_check_height');

        $bank->save();
        return response()->json([
            'status' => 200,
        ]);
    }

/*     public function listBankName(){
        $bank= bank::select('bank_id','bank_name')->get();
        return $bank;
       } */

       public function listBankName()
       {
           return banks::all();
       }

       function getBank($bank_id)
    {
        $banks = DB::table('banks')->where('bank_id', $bank_id)->first();
        return $banks;
    }

    function searchBank($key)
    {
        return bank::where('bank_name', 'Like', "%$key%")
            ->orwhere('bank_type', 'Like', "%$key%")
            ->orwhere('bank_account', 'Like', "%$key%")
            ->get();
    }

    public function updateBank(Request $request, $bank_id){
        $data = $request->validate([
            'symbol' => '',
            'bank_name' => '',
        ]);
    
        $input = $request->all();
        $bank = bank::findOrFail($bank_id);
        $bank->update($input);
        if($bank->save()){
            return response()->json([
            'message' => 'Bank Updated Successfully!',
            'status' => 200,
        ]);}
        return $bank;
    }


}











