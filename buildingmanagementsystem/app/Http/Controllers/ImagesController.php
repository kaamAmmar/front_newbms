<?php

namespace App\Http\Controllers;

use App\Models\images;
use Illuminate\Http\Request;

class ImagesController extends Controller
{
    public function store(Request $request)
    {
    	$this->validate($request, [
    		'title' => 'required',
            'unit_id'=>'required',
            'path' => 'required|image|mimes:jpeg,png,jpg,gif,svg|max:2048',
        ]);


        $input['path'] = time().'.'.$request->path->getClientOriginalExtension();
        $request->path->move(public_path('/users'), $input['path']);


        $input['title'] = $request->title;
        $input['unit_id'] = $request->unit_id;

        images::create($input);


    	return back()
    		->with('success','Image Uploaded successfully.');
    }



}
