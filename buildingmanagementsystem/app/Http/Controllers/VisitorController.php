<?php

namespace App\Http\Controllers;

use App\Models\Visitor;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use Carbon\Carbon;



class VisitorController extends Controller
{


    function addVisitor(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'unit_id' => 'required',
            'visit_name' => 'required|max:200',
            'visit_mobile' => 'required|max:100',
            'visit_issue_date' => 'required', 
            'visit_inttime' => 'required',
            'visit_outtime' => 'required',

        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => 422,
                'errors' => "All Fields Are required !",
            ]);
        } 
    
         else {
                $visitor = new Visitor();
                $visitor->unit_id = $request->input('unit_id');
                $visitor->visit_name = $request->input('visit_name');
                $visitor->visit_mobile = $request->input('visit_mobile');
                //$visitor->visit_issue_date = $request->input('visit_issue_date')->format('Y-m-d');
                $visitor->visit_issue_date=date('Y-m-d', strtotime($request->input('visit_issue_date')));
                $visitor->visit_inttime = $request->input('visit_inttime');
                $visitor->visit_outtime = $request->input('visit_outtime');
                $visitor->sexe = $request->input('sexe');

                
               
                if ($visitor->save()) {
                  
                    return response()->json([
                        'message' => 'Visitor added Successfully !',
                        'status' => 200,
                    ]);
                }
            }
    }
    public function getVisitors(Request $request){
        
        $startDate=$request->query('start');
        $endDate=$request->query('end');
        $visitors =Visitor::
        whereBetween('visit_issue_date', [$startDate, $endDate])
        ->get();
        return response()->json([
            "data" =>$visitors
        ]); 
    
        
    }
    public function listVisitors(){

            // var_dump('ok');
            // exit;
            $user= DB::table('visitors')->
            orderBy('visit_issue_date', 'desc')
            ->skip(0)->take(5)
            ->get();
           
            return $user;
        }
    function searchVisitor($key)
        {
            return Visitor::where('visit_name', 'Like', "%$key%")
                ->orWhere('visit_issue_date', 'Like', "%$key%")
                ->orWhere('visit_inttime', 'Like', "%$key%")
                ->orWhere('visit_outtime', 'Like', "%$key%")
                ->get();
    }
    function getDiff(){
            $v=DB::table('visitors')->where
            ('visit_outtime', '-','visit_outtime')
            ->get();
            return $v;
    }
    function deleteVisitor($id) {    
             $v = Visitor::findOrFail($id);  
               $v->delete();   
                 return response()->json(null); 
        }
    }
  