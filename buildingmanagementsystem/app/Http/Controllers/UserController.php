<?php

namespace App\Http\Controllers;

use App\Models\User;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Dotenv\Exception\ValidationException;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rules\Password;
use Illuminate\Support\Facades\Request as Input;
use CloudinaryLabs\CloudinaryLaravel\Facades\Cloudinary;


class UserController extends Controller
{
    function addUser(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|max:191',
            'user_tel' => 'required|max:191',
            'user_pre_address' => 'required|max:191',
            'user_per_address' => 'required|max:191', 
            'user_designation' => 'required|max:191',
            'password' =>[
                Password::min(8)
                ->letters()
                ->mixedCase()
                ->numbers()
                ->symbols()
                ->uncompromised()
            ],
            'user_status' => 'required',
            'user_type' => 'required',
            'user_nid' => 'required',
            'user_date_creation' => 'required',
            'user_ending_date' => 'required',
             
        ]);

        $val=Validator::make($request->all(),[
            'user_image' => 'image|mimes:jpeg,png,jpg|max:2048'
        ]);

      
        $validatorDate = Validator::make($request->all(), [
            'user_date_creation'   =>  'required|date',
            'user_ending_date'    =>  'required|date|after:user_date_creation',
        ]);


        // we should handle a custom message errors for validator 
        /* if ($validator->fails()) {
            return response()->json([
                'status' => 422,
                'errors' => $validator->errors(),
            ]);
        } */
        if ($validatorDate->fails()) {
              return response()->json([
                'status' => 401,
                'message' => "End Date should Be After Join Date"
            ]);
        }
      
        else {
              $exist = User::where('email', '=', Input::get('email'))
                ->where('building_id', '=', Input::get('building_id'))
                ->exists();
               if ($exist) {
                return response()->json([
                    'status' => 400,
                   'errors' => "This user already exist !",
                 
                ]);
             }
      
              else {
                $user = new User();
                $user->user_name = $request->input('user_name');
                $user->email = $request->input('email');
                $user->password = Hash::make($request->input('password'));
                $user->user_tel = $request->input('user_tel');
                $user->user_nid = $request->input('user_nid');
                $user->user_type = $request->input('user_type');
                $user->user_per_address = $request->input('user_per_address');
                $user->user_pre_address = $request->input('user_pre_address');

                  if($request->hasFile('user_image')){
                    if ($val->fails()) {
                        return response()->json([
                            'status' => 411,
                            'errors' => "Invalid Picture Extension Entered !",
                            //'errors' => $val->errors(),
                        ]);}

                    $image=$request->file('user_image'); 
                    $image_name=time().'.'.$image->getClientOriginalExtension();
                     $image->storeAs('public/users',$image_name);
                    $user->user_image=$image_name;
                  
                }

                $user->building_id = $request->input('building_id');
                $user->user_date_creation = $request->input('user_date_creation');
                $user->user_ending_date = $request->input('user_ending_date');
                $user->user_status = $request->input('user_status');
                $user->user_designation = $request->input('user_designation');
                $user->user_salary = $request->input('user_salary');
                $user->user_member_type = $request->input('user_member_type');
                $user->user_currlang = $request->input('user_currlang');

                if ($user->save()) {
                    $tokenResult = $user->createToken('Personal Access Token');
                    $token = $tokenResult->plainTextToken;

                    return response()->json([
                        'message' => 'Successfully created user!',
                        'status' => 201,
                        'accessToken' => $token,
                    ]);
                }
            }
        }

    }


    function listUser()
    {
        $users=DB::table('users')
        ->where('user_type', '<>',  'S')
        ->get();
        return $users;
    }
    function listOwners()
    {
        $users=DB::table('users')
        ->where('user_type', 'o')
        ->get();
        return $users;
      
    }
    function listOwnersByBuilding($id){
        $users=DB::table('users')
        ->where('user_type','o')
        ->where('building_id',$id)
        ->get();
        return response()->json([
            "data"=>$users, 
          ]);
    }
    function listUserById($id)
    {
        return User::all()->where('building_id', $id);
    }
    function searchUser($key)
    {
        return User::where('user_pre_address', 'Like', "%$key%")
            ->orWhere('user_name', 'Like', "%$key%")
            ->orWhere('user_tel', 'Like', "%$key%")
            ->orWhere('user_nid', 'Like', "%$key%")
            ->orWhere('user_per_address', 'Like', "%$key%")
            ->orWhere('email', 'Like', "%$key%")
            ->orWhere('user_type', 'Like', "%$key%")
            ->orWhere('user_salary', 'Like', "%$key%")
            ->orWhere('building_id', 'Like', "%$key%")
            ->get();
    }

    function searchEmployee($key)
    {  $user = DB::table('users')->where('type', 't')->first();
        return $user::where('user_pre_address', 'Like', "%$key%")
            ->orWhere('user_name', 'Like', "%$key%")
            ->orWhere('user_tel', 'Like', "%$key%")
            ->orWhere('user_nid', 'Like', "%$key%")
            ->orWhere('user_per_address', 'Like', "%$key%")
            ->orWhere('email', 'Like', "%$key%")
            ->orWhere('user_type', 'Like', "%$key%")
            ->orWhere('user_salary', 'Like', "%$key%")
            ->orWhere('building_id', 'Like', "%$key%")
            ->get();
    }
    function countUsers($id)
    {    
           $user = User::count();
           $admin = User::where('user_type', 'a')->count();
           $a = User::where('user_type', 'a')->where('building_id',$id)->count();
           $emp = User::where('user_type', 'e')->where('building_id',$id)->count();
           $u = User::where('building_id',$id)->count();
           $employee = User::where('user_type', 'e')->count();
           $tenant = User::where('user_type', 't')->where('building_id',$id)->count();
           $t = User::where('user_type', 't')->count();
           $owner = User::where('user_type', 'o')->where('building_id',$id)->count();
           $o = User::where('user_type', 'o')->count();
           return['user'=>$user, 'admin'=>$admin, 'adminById'=>$a, 'emp'=>$emp, 'userById'=>$u,
        'owner'=>$o, 'tenantById'=>$tenant,'employee'=>$employee, 'tenant'=>$t, 'ownerById'=>$owner];
    }
    function countUsersById($id)
    {
        $user=User::where('building_id',$id)->count();
        return['user'=>$user];
    }

    function percentageUsers()
    {
        $owner = DB::table('users')->where('user_type', 'o')->count()*100/User::count();
        $admin =  DB::table('users')->where('user_type', 'a')->count()*100/User::count();
        $t =  DB::table('users')->where('user_type', 't')->count()*100/User::count();
        $emp =  DB::table('users')->where('user_type', 'e')->count()*100/User::count();
        $s =  DB::table('users')->where('user_type', 'S')->count()*100/User::count();
        return['owner'=>round($owner),'s'=>round($s), 'admin'=>round($admin), 'tenant'=>round($t), 'emp'=>round($emp)];
    }
 
  
    function getUser($id)
    {
        $user = User::select('*')->where('user_id', $id)->first();
        return $user;
    }
    function getType($key)
    {
        $user= User::select('user_type')->where('email', '=', "$key")->get();
        return $user;
    }
   
    /*function updateUser($user_id, Request $req)
    {       $user=User::where('user_id', $user_id)->first();
        if ($user) {
            $user->user_name = $req->user_name;
            $user->email = $req->email;
            $user->password = $req->password;
            $user->user_tel = $req->user_tel;
            $user->user_nid = $req->user_nid;
            $user->user_per_address = $req->user_per_address;
            $user->user_pre_address = $req->user_pre_address;
            $user->update();
            return response()->json([
                'status' => 200,
                "user" => "User Updated Successfully",
            ]);
        }
    }*/

          /*$data['user_name'] = $request['user_name'];
          $data['user_pre_address'] = $request['user_pre_address'];
          $data['user_per_address'] = $request['user_per_address'];
          $data['user_tel'] = $request['user_tel'];
          $data['user_nid'] = $request['user_nid'];
          $data['user_currlang'] = $request['user_currlang'];*/

        /*  User::where("user_id",$user_id) ->update([
            'user_name' => $request->user_name,
            'user_pre_address'=> $request->user_pre_address,
            'user_per_address' => $request->user_per_address,
            'user_tel' => $request->user_tel,
            'user_nid' => $request->user_nid,
            'user_currlang' => $request->user_currlang

          ]);
  
       
          return response()->json([
            'message' => 'Successfully updated user!',
            'success' => true,
        ], 200);
  
   
      //  return $response;
  */
    public function updateUser(Request $request, $user_id){
    $data = $request->validate([
        'user_name' => '',
        'user_pre_address' => '',
        'user_per_address' => '',
        'password' => '',
        'user_currlang' => '',
        'user_nid' => '',
        'user_tel' => '',
    ]);

    $input = $request->all();
    $user = User::findOrFail($user_id);
    $user->update($input);
    if($user->save()){
    return response()->json([
        'message' => 'Successfully updated user!',
        'status' => 200,
    ]);}
    return $user;
}

      /*  public function updatePicture(Request $request,$user_id){
            $data = $request->validate([
              
                'user_image' => '',
             
            ]);
        
        $data = Cloudinary::upload(
            $request->file('user_image')->getRealPath(),
            [
                'folder' => 'Testing'
            ]
        )->getSecurePath();
        User::where("user_id",$user_id)->update($data);

        return response()->json([
            'message' => 'Successfully updated Picture!',
            'success' => true,
        ], 200);
}*/
public function updatePicture(Request $request, $user_id){

    $image_details= User::select('public_id', 'user_image')->where('user_id',$user_id)->first();
    $user_image=$image_details->user_image;
    $user_image_split = explode('/', $user_image);

    $image_id = explode('.', $user_image_split[sizeof($user_image_split)-1]);

    if ($image_id != null) {        
            try { 
               return Cloudinary::destroy('Testing/'.$image_id[0]);    
            } catch (\Exception $e) { 
                return $e->getMessage();
            }
            return 'not deleted';
            }
            $new_user_image = Cloudinary::upload(
                $request->file('user_image')->getRealPath(),
                [
                    'folder' => 'Testing'
                ]
            )->getSecurePath();
            $user = User::find($user_id);
            $user->public_id = $image_id;
            $user->user_image = $new_user_image;
            $user->update();
            return back()->with('success_msg', 'Media successfully updated!');
}
    
    function delete($id)
    {    

       $user=user::findOrFail($id);
       // $result = User::where('user_id', $id);
       $image_name=$user->user_image;

        //if ($result) {
           if(Storage::exists('public/users/'.$image_name)){
            Storage::delete('public/users/'.$image_name);
            $user->delete();
            return response()->json([
                "result" => "user has been deleted",
               ]); 
           }else{
            return response()->json([
                "result" => "Operation failed",
               ]); 
           }
         
           
            //return [];

       /* } else {
            return ["result" => "Operation failed"];
        }*/
    }
    /**
     * Login user and create token
     *
     * @param  [string] email
     * @param  [string] password
     * @param  [boolean] remember_me
     */

    public function login(Request $request)
    {
        $request->validate([
            'email' => 'required|string|email',
            'password' => 'required|string',
            'remember_me' => 'boolean'
        ]);

        $credentials = request(['email', 'password']);
        if (!Auth::attempt($credentials)) {
            return response()->json([
                'status' => 401,
                'message' => 'Unauthorized'
            ]);
        }
        $user = $request->User();
        $tokenResult = $user->createToken('Personal Access Token');
        $token = $tokenResult->plainTextToken;
        return response()->json([
            'status' => 200,
            'accessToken' => $token,
            'email' => $user['email'],
            'password' => $user['password'],
            'user_name' => $user['user_name'],
            'user_type' => $user['user_type'],
            'building_id' => $user['building_id'],
            'user_id' => $user['user_id'],
            'token_type' => 'Bearer',
            'message' => "Success"
        ]);
    }
    /* {
        $request->validate([
            'email' => 'required|email',
            'password' => 'required', 
        ]);

        $user = User::where('email', $request->email)->first();
 
        if (!$user || !Hash::check($request->password, $user->password)) {
            throw ValidationException::withMessages([
                'email' => ['The provided credentials are incorrect.'],
            ]);
        }
      else{
        return response()->json([
            'status' => 200,
        ]);
                 $user->token = $user->createToken('web')->plainTextToken;
                }
                //return new AuthenticationResource($user);

    }*/
    public function user(Request $request)
    {
        return response()->json($request->user());
    }
    public function logout(Request $request)
    {
        $request->user()->tokens()->delete();

        return response()->json([
            'message' => 'Successfully logged out'
        ]);
    }

function getEmployees(){
   
   $user=User::where("user_type", 'e' )->get();
   return $user;
}
function getOwner($id){
   
    $user=User::where("user_type", 'o' )->where('building_id', $id)->get();
    return $user;
 }

function getTenant($id){
   
    $user=User::where("user_type", 't' )->where('building_id', $id)->get();
    return $user;
 }

    function listTenants()
    {
        $users=DB::table('users')
        ->where('user_type', 't')
        ->get();
        return $users;
    }
    function countAdmin()
    {
        $user=User::count();
        $admin = User::where('user_type', 'a')->count();
        return['admin'=>$admin];
    }
    
    function countTenants()
    {
        $user=User::count();
        $Tenants = User::where('user_type', 't')->count();           
        return response()->json(
         ['Tenants'=>$Tenants]
        );
    }

    function countTenantById($id)
    {
        $user=User::count();
        $Tenants = User::where('user_type', 't')->where('building_id',$id)->count();   
        return['Tenants'=>$Tenants];
    }
    function countAdminById($id)
    {
        
            $user=User::count();
            $admin = User::where('user_type', 'a')->where('building_id',$id)->count();
            return['admin'=>$admin];
    }
    function countEmpById($id)
    {
        $user=User::count();
        $Employees = User::where('user_type', 'E')->where('building_id',$id)->count();   
        return['Employees'=>$Employees];
    }
    function countOwnerById($id)
    {
        $user=User::count();
        $Owner = User::where('user_type', 'o')->where('building_id',$id)->count();   
        return['Owner'=>$Owner];
    }
    function getUserToLogin()
    {
        $user=User::select('user_id','password','user_type','email')->get();
        return response()->json($user);
    }
    function getUserToSendEmail(){
        $users=DB::table('users')
        ->where('building_id',2)
        ->where('user_type','<>','S')
        ->get();
        return response()->json([
          "data" =>  $users
        ]); 
    }
    function getTenantsByStatus(Request $request){
        $status=$request->query('status');
        $building=$request->query('building_id');
        $tenants;
        if($status==-1){
        $tenants=User::where('building_id', $building)
        ->where('user_type','T')->get();
        }else{
        $tenants=User::where('building_id', $building)
        ->where('user_status', $status)
        ->where('user_type','T')->get();
        }
       
        return response()->json([
            "data"=>$tenants
        ]);
    }
    
}
