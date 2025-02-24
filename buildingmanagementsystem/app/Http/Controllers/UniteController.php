<?php

namespace App\Http\Controllers;

use App\Models\Unite;
use App\Models\type;
use CloudinaryLabs\CloudinaryLaravel\Facades\Cloudinary;
use Illuminate\Support\Facades\Validator;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\Request as Input;


class UniteController extends Controller
{
    public function addUnite(Request $request)
    {
        $exist=0;
        $roomnumber=(int)Input::get('unit_roomnumber');
        $validator = Validator::make($request->all(), [
            'unit_name' => 'required|max:191',
            'building_id' => 'required',
            'floor_id' => 'required',
            'type_id' => 'required',
            'unit_roomnumber' =>'required' 
        ]);
        $unit_roomnumbers= DB::table('unites')->select('unit_roomnumber')->where('floor_id', Input::get('floor_id'))
                                         ->where('building_id', Input::get('building_id'))
                                          ->get(); 
        
        if ($validator->fails()) {
            return response()->json([
                'status' => 422,
                'errors' => "All Fields Are required !",
            ]);
        } else {
           
            foreach($unit_roomnumbers as $unit_roomnumber)
                {
                   
                    if(($unit_roomnumber->unit_roomnumber == $roomnumber)){
                        $exist=1;
                   
                   }
                }
                
            
            if($exist==1){
                 return response()->json([
                     'status' => 400,
                     'errors' => "exist !",
                 ]);
     
                }else {

               
            $unit = new Unite();
            $unit->unit_name = $request->input('unit_name');
            $unit->building_id = $request->input('building_id');
            $unit->user_id = $request->input('user_id');
            $unit->frais_percent = $request->input('frais_percent');
            $unit->floor_id = $request->input('floor_id');
            $unit->type_id = $request->input('type_id');
            $unit->unit_status = $request->input('unit_status');
            $unit->unit_roomnumber = $request->input('unit_roomnumber');
            $unit->unit_added_date = $request->input('unit_added_date');
            $unit->unit_rent_per_month = $request->input('unit_rent_per_month');

            // $unit->unit_pictures = $request->file('unit_pictures'); 
            $allUploadApiReponse = array();
            
        if($request->file('unit_pictures'))
            {
                foreach ($unit->unit_pictures = $request->file('unit_pictures') as $imagefile) {

                $uploadedFileUrl = cloudinary()->upload(
                    ($imagefile)->getRealPath(),
                    [
                        'folder' => 'Units',
                        'discard_original_filename' => true,

                    ]
                )->getSecurePath();
                array_push($allUploadApiReponse, $uploadedFileUrl);
            }
        }
            // To check content
            //print_r($allUploadApiReponse);
            $unit->unit_pictures = $allUploadApiReponse;
            $unit->save();

            return response()->json([
                'status' => 200,
                'message' => "Unit Added Successfully"

            ]);
            
        }
        }
     

}
     function list($id)
    {
        $unites= Unite::all()->where('building_id', $id);

        return response()->json([
            "data"=>$unites
        ]);
    }
    function listAll()
    {
        // var_dump('ok');
        // exit;
        return Unite::all();
    }
 /* function listUnite(){

      $types = DB::table('floors')->select('floor_name as label', 'floor_id')->get();
     
      foreach ($types as $type) {
        $type->children = DB::table('unites')->where('floor_id', $type->floor_id)->select('unit_name as label', 'unit_id as value')->get();
      }
      return $types;
}*/
   function listUnite(){

    $types = DB::table('floors')->select('floor_name as label', 'floor_id as key','floor_name as data')->get();
   
    foreach ($types as $type) {
      $type->children = DB::table('unites')->where('floor_id', $type->key)->select('unit_name as label', 'unit_id as key','unit_id as data')->get();
    }
    return $types;
}
    function deleteUnit($id)
    {
    //     var_dump('ok bb');
    // exit;
        $result = Unite::where('unit_id', $id)->delete();
        if ($result) {
            return ["result" => "unit has been deleted"];
        } else {
            return ["result" => "Operation failed"];
        }
    }

    function getUnit($id)
    {
        $unit= Unite::select('*')->where('unit_id', $id)->first();
        return $unit;
    }
    function getRent($id)
    {
        $unit= Unite::where('unit_id', $id)->get();
        return $unit;
    }
    function searchUnit($key)
    {
        return Unite::where('unit_name', 'Like', "%$key%")
        ->orWhere('unit_type', 'Like', "%$key%")
        ->orWhere('unit_status', 'Like', "%$key%")
        ->orWhere('floor_id', 'Like', "%$key%")
        ->get();
    }
    function countUnit()
    {
       $unit= Unite::count();
        // $u= Unite::where('building_id',$id)->count();
        // var_dump('ok');
        // exit;
        // return['unitById'=>$u, 'unit'=>$unit];
        return['unit'=>$unit];

    }
    function countUnitById($id)
    {
       $unit= Unite::count();
        $u= Unite::where('building_id',$id)->count();
        // var_dump('ok');
        // exit;
        return ['unit'=>$u];
        // return['unit'=>$unit];

    }
    public function updateUnit(Request $request, $unit_id){
        
    
        $input = $request->all();
        $unit = Unite::findOrFail($unit_id);
        $unit->update($input);
        if($unit->save()){
          return response()->json([
            'message' => 'Successfully updated unite!',
            'status' => 200,
        ]);}
        return $unit;
    }
    public function updateFl(Request $request, $floor_id){
        // $data = $request->validate([
        //     'floor_name' => '',
        //     'floor_num' => '',
        //     'floor_elevator' => '',
        //     'floor_area' => '',
        //     'floor_added_date' => '',          
        // ]);
    
        $input = $request->all();
        $floor = Unite::findOrFail($floor_id);
        $floor->update($input);
        if($floor->save()){
          return response()->json([
            'message' => 'Floor updated Successfully!',
            'status' => 200,
        ]);}
        return $floor;
    }
    public function getUnitsByStatus(Request $request){
        $status = $request->query('status');
        $building = $request->query('building_id');
        $units;
        if($status==-1){
        $units=Unite::where('building_id', $building)
        ->get();
        }else{
        $units=Unite::where('building_id', $building)
        ->where('unit_status',$status)
        ->get();
        }
     

        return response()->json([
          "data" =>$units
        ]);
    }
  
}