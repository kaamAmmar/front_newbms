<?php

namespace App\Http\Controllers;

use App\Models\type;
use Illuminate\Http\Request;

class TypeController extends Controller
{
   public function listUnitTypes(){
    $type= type::select('unit_type','type_id')->get();
    return $type;
   }
   public function listPeriodTypes(){
      $type= type::select('periodicity','type_id')->get();
      return $type;
     }
     public function listCurrency(){
      $type= type::select('currency','type_id')->get();
      return $type;
     }
     public function listBills(){
      $bill= type::select('bill','type_id')->where('bill', '!=', '')->get();
      return $bill;
     }
}
