<?php

namespace App\Http\Controllers;

use App\Models\Owner;
use Illuminate\Support\Facades\Validator;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Request as Input;


class OwnerController extends Controller
{

    function addOwner(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'name' => 'required|max:191',
            'email' => 'required|max:191',
            'telephone' => 'required|max:191',
            'cin' => 'required|max:191',
            'presentAdress' => 'required|max:191',
            'permenantAdress' => 'required|max:191',
            'file' => 'required|image|mimes:jpeg,png,jpg|max:2048',
            'unit=>required|max:191'

        ]);
        if ($validator->fails()) {
            return response()->json([
                'status' => 422,
                'errors' =>"All Fields Are required !",
            ]);
        }
        else if (Owner::where('email', '=', Input::get('email'))
        ->exists()) {
           
                 return response()->json([
                    'status' => 400,
                    'errors' => "An Owner with this email already exist !",
                ]);
            }
            else if (Owner::where('cin', '=', Input::get('cin'))
            ->exists()) {
               
                     return response()->json([
                        'status' => 401,
                        'errors' => "This NID IS Already Attached to another Owner !",
                    ]);
                }
                else if (Owner::where('telephone', '=', Input::get('telephone'))
                ->exists()) {
                   
                         return response()->json([
                            'status' => 402,
                            'errors' => "This Phone Number IS Already Attached to another Owner !",
                        ]);
                    }        

         else {
            $owner = new Owner();
            $owner->name = $request->input('name');
            $owner->email = $request->input('email');
            $owner->password = $request->input('password');
            $owner->telephone = $request->input('telephone');
            $owner->cin = $request->input('cin');
            $owner->presentAdress = $request->input('presentAdress');
            $owner->permenantAdress = $request->input('permenantAdress');
            $owner->file_path = $request->file('file')->store('owners');
            $owner->unit = $request->input('unit');

            $owner->save();
            return response()->json([
                'status' => 200,
                'message' => "Owner Added Successfully"
            ]);
        }
    
}
    function listOwner()
    {
        return Owner::all();
    }

    function delete($id)
    {
        $result = Owner::where('id', $id)->delete();
        if ($result) {
            return ["result" => "owner has been deleted"];
        } else {
            return ["result" => "Operation failed"];
        }
    }
    function getOwner($id)
    {

        return Owner::find($id);
    }
    function updateOwner($id, Request $req)
    {
        $owner = Owner::find($id);
        if ($owner) {
            $owner->name = $req->input('name');
            $owner->email = $req->input('email');
            $owner->password = $req->input('password');
            $owner->telephone = $req->input('telephone');
            $owner->cin = $req->input('cin');
            $owner->permenantAdress = $req->input('permenantAdress');
            if ($req->file('file')) {
                $owner->file_path = $req->file('file')->store('owners');
            }

            $owner->save();
            return response()->json([
                'status' => 200,
                "owner" => "Product Updated Successfully",
            ]);
        }
    }
    function search($key)
    {
        return Owner::where('presentAdress', 'Like', "%$key%")
            ->orWhere('name', 'Like', "%$key%")
            ->orWhere('telephone', 'Like', "%$key%")
            ->orWhere('cin', 'Like', "%$key%")
            ->orWhere('permenantAdress', 'Like', "%$key%")
            ->orWhere('email', 'Like', "%$key%")
            ->get();
    }
    function countOwners()
    {
        return Owner::count();
    }
}
