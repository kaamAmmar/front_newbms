<?php

namespace App\Http\Controllers;

use App\Models\periode;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class PeriodeController extends Controller
{
    /**
     * Display a listing of the resource.
     *
     * @return \Illuminate\Http\Response
     */
    public function addPeriod(Request $request)
    {
        $annee=$request->input('year');
        $values=[
            1=>"Mensuel",
            2=>"Bimestriel",
            3=>"Trimestriel",
            4=>"Quadrimestriel",
            5=>"Semestriel",
            6=>"Annuel",

        ];
        $keys=[
        1=>"M",
        2=>"B",
        3=>"T",
        4=>"Q",
        5=>"S",
        6=>"A",
        ];
        
        $array1=[1,2,3,4,6,12];
        $array2=[12,6,4,3,2,1];
        $bimonthlyPeriods = [
            1 => 'Jan-Feb',
            2 => 'Mar-Apr',
            3 => 'May-Jun',
            4 => 'Jul-Aug',
            5 => 'Sep-Oct',
            6 => 'Nov-Dec'
        ];
        $trimesters = [
            1 => 'Jan-Mar',
            2 => 'Apr-Jun',
            3 => 'Jul-Sep',
            4 => 'Oct-Dec'
        ];
        $Quatrimestes = [
            1 => 'Jan-Apr',
            2 => 'May-Aug',
            3 => 'Sep-Dec'
        
        ];
        $semestres = [
            1 => 'Jan-Jun',
            2 => 'Jul-Dec',
        ];

       for($itr=1;$itr<=6;$itr++){
             $key=$keys[$itr];
             $value=$values[$itr]; 
             $max=$array2[$itr-1];   
             $f=$array1[$itr-1];    
            for ($i=1,$month=1,$f; $i<=$max ; $i++){
                $periode =new Periode; 
                $periode->periode_year= $annee;
                $periode->periode_periodicity=$value;
                $periode->periode_rang=$i;
                $periode->periode_startdate=$annee."-".$month."-"."01"; 
                $day = cal_days_in_month(CAL_GREGORIAN, ($month+$f-1), $annee);
                $periode->periode_enddate=$annee."-".($month+$f-1)."-".$day;
                $periode->periode_code=$annee.$key.$i;
                if($f==1){
                    $carbonDate = \Carbon\Carbon::createFromFormat('Y-m-d',($annee."-".$month."-"."01"));
                    $yearMonth = $carbonDate->format('M Y');
                    $periode->periode_libelle=$yearMonth;
                }else if($f==2){
                $carbonDate = \Carbon\Carbon::createFromFormat('Y-m-d',($annee."-".$month."-"."01"));
                 $periodNumber = ceil($carbonDate->month / 2);
                 $periodName = $bimonthlyPeriods[$periodNumber];
                 $year = $carbonDate->year;
                 $yearPeriod = $periodName . ' ' . $year;
                 $periode->periode_libelle=$yearPeriod;
                }else if ($f==3){
                    $carbonDate = \Carbon\Carbon::createFromFormat('Y-m-d',($annee."-".$month."-"."01"));
                    $periodNumber = ceil($carbonDate->month / 3);
                    $trimesterName = $trimesters[$periodNumber];
                    $year = $carbonDate->year;
                    $yearPeriod = $trimesterName . ' ' . $year;
                    $periode->periode_libelle=$yearPeriod;
                }
            else if ($f==4){
                $carbonDate = \Carbon\Carbon::createFromFormat('Y-m-d',($annee."-".$month."-"."01"));
                $periodNumber = ceil($carbonDate->month / 4);
                $periodName= $Quatrimestes[$periodNumber];
                $year = $carbonDate->year;
                $yearPeriod = $periodName  . ' ' . $year;
                $periode->periode_libelle=$yearPeriod;
           }else if ($f==6){
            $carbonDate = \Carbon\Carbon::createFromFormat('Y-m-d',($annee."-".$month."-"."01"));
            $periodNumber = ceil($carbonDate->month / 6);
            $semestreName = $semestres[$periodNumber];
            $year = $carbonDate->year;
            $yearPeriod = $semestreName . ' ' . $year;
            $periode->periode_libelle=$yearPeriod;

           }else if ($f==12){
            $periode->periode_libelle="annee".' '.$annee;
            }
                $month=$month+$f;
                $periode->save();
            }
        }

        return response()->json([
            "status" =>  200, 
            "msg"=> "Year added successfully "
         ]); 
    }
    public function getPeriodes(){
        
        $periodes=DB::table('periodes')->select('periode_year as label')
        ->groupBy('periode_year')
        ->get();
         foreach($periodes as $periode){
            $periode->children = DB::table('periodes')
            ->select('periode_code as data', 'periode_libelle as label','periode_id as key')
            ->where('periode_periodicity','Mensuel')
            ->where('periode_year',$periode->label)
            ->get();
         }

        return response()->json([
            "data"=>$periodes
         ]); 
    }
    public function  getAllPeriodes(){
        $periodes=DB::table('periodes')
        ->select('periode_id','periode_year','periode_periodicity',
        'periode_rang','periode_startdate',
        'periode_enddate','periode_code','periode_libelle',)
        ->get();
      return response()->json([
        'data' => $periodes
      ]);
    }

    public function deleteYear(Request $request){
        $year = $request->query("year"); 
        $periode = Periode::query();
        $periode->where('periode_year', $year)->delete();
        return response()->json([
            "test" => $year 
        ]);
    }

}
