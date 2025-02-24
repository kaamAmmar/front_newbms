<?php

namespace App\Http\Controllers;

use App\Models\complain;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\DB;

use CloudinaryLabs\CloudinaryLaravel\Facades\Cloudinary;

use Carbon\Carbon;

class ComplainController extends Controller
{
    function addComplain(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'compl_title' => 'required',
            'compl_description' => 'required', 
            'compl_date' => 'required',
            'compl_job_status' => 'required', 
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => 422,
                'errors' => "All Fields Are required !",
            ]);
        } 
    
         else {
                $compl = new complain();
                $compl->building_id = $request->input('building_id');
                $compl->user_id = $request->input('user_id');
                //$visitor->visit_issue_date = $request->input('visit_issue_date')->format('Y-m-d');
                $compl->compl_date=date('Y-m-d', strtotime($request->input('compl_date')));
                $compl->compl_title = $request->input('compl_title');
                $compl->compl_job_status = $request->input('compl_job_status');
                $compl->compl_assigned_to = $request->input('compl_assigned_to');
                $compl->compl_solution = $request->input('compl_solution');
                $compl->compl_complainBy = $request->input('compl_complainBy');
                $compl->compl_name = $request->input('compl_name');
                $compl->compl_email = $request->input('compl_email');
                $compl->compl_description = $request->input('compl_description');
                $compl->compl_phone = $request->input('compl_phone');
                $allUploadApiReponse = array();

                foreach ($compl->compl_pictures = $request->file('compl_pictures') as $imagefile) {
    
                    $uploadedFileUrl = cloudinary()->upload(
                        ($imagefile)->getRealPath(),
                        [
                            'folder' => 'Complains',
                            'discard_original_filename' => true,
    
                        ]
                    )->getSecurePath();
                    array_push($allUploadApiReponse, $uploadedFileUrl);
                }
                // To check content
                print_r($allUploadApiReponse);
                $compl->compl_pictures = $allUploadApiReponse;  
                $compl->save();
             
                  
                    return response()->json([
                        'message' => 'Complain added Successfully !',
                        'status' => 200,
                    ]);
            }
        }
        public function updateStatus(Request $request, $compl_id){
            $data = $request->validate([
                'compl_job_status' => ''
            ]);
            $input = $request->all();
            $compl = complain::findOrFail($compl_id);
            $compl->update($input);
            if($compl->save()){       
              return response()->json([
                'message' => ' Updated Successfully !',
                'status' => 200,
            ]);}
            return $compl;

        }
        public function updateComplain(Request $request, $compl_id){
            $data = $request->validate([
              
                'compl_job_status' => '',
             
             
            ]);
            $input = $request->all();
            $compl = complain::findOrFail($compl_id);
            $compl->update($input);
            if($compl->save()){       
              return response()->json([
                'message' => 'Complain Updated Successfully !',
                'status' => 200,
            ]);}
            return $compl;
        }
    
        function listComplain()
        {
            // return complain::all();
            return response()->json([
                complain::all(),
           ]);
        }
        public function getComplainByDate(){
            $compl= complain::
            orderBy('compl_date', 'desc')
            ->skip(0)->take(5)
            ->get();
            return $compl;
        }
      public function getComplainByBuilding($id){
         $compl = DB::table('complains')->where('building_id', $id)->first();
        return response()->json([
            $compl,
           
        ]);
      }
      public function getComplUser($idd){
        $c = complain::select('user_id','compl_id', 'compl_description', 'compl_title')->where('user_id', $idd)->get();
       return $c;
     }
        function getComplain($id)
        {
            $compl= complain::select('compl_pictures','compl_id')->where('compl_id', $id)->get();
            return $compl;
        }
        function getComp($id)
        {
            $comp = complain::where('compl_id', $id)->first();
            return $comp;
        }
        function countComplain()
        {
            //return complain::count();
            // 
            $count=complain::count();
            return response()->json([
                "count"=> $count
            ]);
        }
        function getComplainById($id)
        {
            $compl = DB::table('complains')->where('compl_id', $id)->first();
            return $compl;
        }
        function deleteComplain($id)
        {
            $result = complain::where('compl_id', $id)->delete();
            if ($result) {
                return ["result" => "complain has been deleted"];
            } else {
                return ["result" => "Operation failed"];
            }
        }
        function searchComplain($key)
        {
            return complain::where('compl_name', 'Like', "%$key%")
                ->orWhere('compl_date', 'Like', "%$key%")
                ->orWhere('compl_assigned_to', 'Like', "%$key%")
                ->orWhere('compl_complainBy', 'Like', "%$key%")
                ->orWhere('compl_date', 'Like', "%$key%")
                ->orWhere('compl_email', 'Like', "%$key%")
                ->orWhere('compl_solution', 'Like', "%$key%")
                ->orWhere('compl_description', 'Like', "%$key%")
                ->orWhere('compl_title', 'Like', "%$key%")
    
                ->get();
        }
     
}
