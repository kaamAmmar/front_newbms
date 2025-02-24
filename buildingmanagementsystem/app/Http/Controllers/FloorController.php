<?php

namespace App\Http\Controllers;

use App\Models\Floor;
use App\Models\building;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Request as Input;

class FloorController extends Controller
{

    function addFloor(Request $request)
    {

        $validator = Validator::make($request->all(), [
            'floor_name' => 'required|max:200',
            'floor_num' => 'required',
            'floor_elevator' => 'required',
            'floor_area' => 'required',
            'building_id' =>'required'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => 422,
                'errors' => 'all fields are required',
            ]);
        } else {
            $exist = Floor::where('floor_name', '=', Input::get('floor_name'))
                ->where('floor_elevator', '=', Input::get('floor_elevator'))
                ->where('floor_area', '=', Input::get('floor_area'))
                ->where('building_id', '=', Input::get('building_id'))
                ->where('floor_num', '=', Input::get('floor_num'))
                ->exists();

            if ($exist) {
                return response()->json([
                    'status' => 400,
                    'errors' => "This floor already exist !",
                ]);
            } else {
                $floor = new floor();
                $floor->floor_name = $request->input('floor_name');
                $floor->floor_num = $request->input('floor_num');
                $floor->floor_elevator = $request->input('floor_elevator');
                $floor->floor_area = $request->input('floor_area');
                $floor->floor_added_date = $request->input('floor_added_date');
                $floor->building_id = $request->input('building_id');

                $floor->save();
                return response()->json([
                    'status' => 200,
                    'data'=>$floor,
                    'message' =>'Floor added Successfully!'
                ]);
            }
        }
    }
    public function updateFloor(Request $request, $floor_id){
        $data = $request->validate([
            'floor_name' => '',
            'floor_num' => '',
            'floor_elevator' => '',
            'floor_area' => '',
            'floor_added_date' => '',          
        ]);
    
        $input = $request->all();
        $floor = Floor::findOrFail($floor_id);
        $floor->update($input);
        if($floor->save()){
    
          return response()->json([
            'message' => 'Floor updated Successfully!',
            'status' => 200,
        ]);}
        return $floor;
    }
     
    function listFloor()
    {
        return Floor::all();
    }
    function listFloorBuilding($id)
    {

        return Floor::where('building_id',$id)->get();
    }
    function floorByBuilding()
    {
        $buildings = Floor::all();
        foreach ($buildings->build as $building) {
            $floors = Floor::where('building_id', $building->floor_id)->get();
            $building->floors = $floors;
        }
        return $buildings;
    }
    function getFloor($id)
    {
        $floor= Floor::where('floor_id', $id)->first();
        return $floor;
    }
    function searchFloor($key)
    {
       
      
         /*return response()->json([
            "status" =>200,
            "data"=>$key
         ]);*/
         
       $floors= Floor::where('building_id', '=', 2 )
               ->where(function(Builder $query) use ($key) {
                $query->where('floor_num', 'Like', "%$key%")
                ->orwhere('floor_name', 'Like', "%$key%")
                ->orwhere('floor_area', 'Like', "%$key%")
                ->orwhere('floor_elevator', 'Like', "%$key%")
                ->orwhere('floor_added_date', 'Like', "%$key%");  
            })
            ->get();
        
       
        return  $floors;
      
    }
    function countFloors($id)
    {
      $floor=$input=Floor::count();
      $f=Floor::where('building_id',$id)->count();
      return['floor'=>$floor, 'floorById'=>$f];

    }
    function countFloorById($id)

    {
      $floor=$input=Floor::count();
      $f=Floor::where('building_id',$id)->count();
      return ['floor'=>$f];

    }
    function deleteFloor($id)
    {
    //     var_dump('ok bb');
    // exit;
        $result = Floor::where('floor_id', $id)->delete();
        if ($result) {
            return ["result" => "floor has been deleted"];
        } else {
            return ["result" => "Operation failed"];
        }
    }
   
}
