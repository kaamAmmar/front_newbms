<?php

namespace App\Http\Controllers;

use App\Models\Employee;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class EmployeeController extends Controller
{
    function addEmployee(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'name' => 'required|max:191',
            'email' => 'required|max:191',
            'nid' => 'required|max:191',
            'contact' => 'required|max:191',
            'designation' => 'required|max:191',
            'presentAdress' => 'required|max:191',
            'permenantAdress' => 'required|max:191',
            'file' => 'required|image|mimes:jpeg,png,jpg|max:2048',
            'salary_per_month' => 'required|max:191',
        ]);
        if ($validator->fails()) {
            return response()->json([
                'status' => 422,
                //'errors' => $validator->messages(),
            ]);
        }
        $validatorDate = $validator = Validator::make($request->all(), [
            'join_date'   =>  'required|date',
            'end_date'    =>  'required|date|after:join_date',
        ]);

        if ($validatorDate->fails()) {
            return response()->json([
                'status' => 400,
                'message' => "End Date should Be After Join Date"
            ]);
        } else {
            $emp = new Employee();
            $emp->name = $request->input('name');
            $emp->email = $request->input('email');
            $emp->password = $request->input('password');
            $emp->contact = $request->input('contact');
            $emp->nid = $request->input('nid');
            $emp->designation = $request->input('designation');
            $emp->presentAdress = $request->input('presentAdress');
            $emp->permenantAdress = $request->input('permenantAdress');
            $emp->salary_per_month = $request->input('salary_per_month');
            $emp->join_date = $request->input('join_date');
            $emp->end_date = $request->input('end_date');
            $emp->status = $request->input('status');
            $emp->file_path = $request->file('file')->store('employees');
            $emp->save();
            return response()->json([
                'status' => 200,
                'message' => "Employee Added Successfully"
            ]);
        }
    }
    function listEmployee()
    {
        return Employee::all();
    }
    function delete($id)
    {
        $result = Employee::where('id', $id)->delete();
        if ($result) {
            return ["result" => "Employee has been deleted"];
        } else {
            return ["result" => "Operation failed"];
        }
    }
    function getEmployee($id)
    {

        return Employee::find($id);
    }

    function searchEmployee($key)
    {
        return Employee::where('presentAdress', 'Like', "%$key%")
            ->orWhere('name', 'Like', "%$key%")
            ->orWhere('contact', 'Like', "%$key%")
            ->orWhere('status', 'Like', "%$key%")
            ->orWhere('permenantAdress', 'Like', "%$key%")
            ->orWhere('email', 'Like', "%$key%")
            ->orWhere('designation', 'Like', "%$key%")
            ->orWhere('join_date', 'Like', "%$key%")
            ->orWhere('end_date', 'Like', "%$key%")
            ->get();
    }
    
   
    function countEmployees()
    {
           $user=User::count();
           $employees = User::where('user_type', 'E')->count();
         return ["employees" => $employees];
    }

}
