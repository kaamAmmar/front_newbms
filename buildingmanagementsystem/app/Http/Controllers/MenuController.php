<?php

namespace App\Http\Controllers;

use App\Models\menu;
use Illuminate\Http\Request;

class MenuController extends Controller
{
    public function addMenu(Request $request)
    {
        $input = $request->all();
        $input['parent_id'] = empty($input['parent_id']) ? 0 : $input['parent_id'];
        $input['menu_name'] = empty($input['menu_name']) ? 0 : $input['menu_name'];
        $input['menu_order'] = empty($input['menu_order']) ? 0 : $input['menu_order'];
        $input['menu_level'] = empty($input['menu_level']) ? 0 : $input['menu_level'];
        $input['menu_admin'] = empty($input['menu_admin']) ? 0 : $input['menu_admin'];
        $input['menu_superuser'] = empty($input['menu_superuser']) ? 0 : $input['menu_superuser'];
        Menu::create($input);
        return back()->with('success', 'Menu added successfully.');
    }

    public function showMenu(){

                
        return

        Menu::with('childs')->where('menu_level', '=', 2)
        ->distinct()->get()
        //->toArray()
        ->map(function($item){

            
                return
             [
                'menu_name' => $item->menu_name,
                'menu_icon' => $item->menu_icon,
                'navLink' => $item->navLink,


               // 'menu_parentid' => $item->menu_parentid,   
             ];   

        });
    

           
           /* return [
            'menus' => Menu::whereColumn('menu_parentid','menu_id')
            ->distinct()
               ->get() 
                ->map(function($item){
                   return [
                     'menu_id'   => $item->menu_id,
                     'menu_name' => $item->menu_name,
                     'menu_icon' => $item->menu_icon,
        ];
      
})];}*/
    }
      
      
        /* return [
            'menus' => Menu::where('menu_level', '!=','1')
                ->get()
                ->map(function($item){
                    return [
                        'menu_name' => $item->menu_name,
                       // 'menu_parentid' => $item->menu_parentid,    


                    ];                        

                })

        ];*/

    
    
    public function showMenuById(){
        
            return Menu::where('menu_parentid', '=', -1)
            ->get();
    }

    public function showChildrenMenuById($id){
        
        
        return Menu::where('menu_parentid', '=', $id)
        ->get();
    }
    public function all(){
      /*  $menuCollection = Menu::all();
        foreach ($menuCollection as $parentMenu){
            if ($parentMenu->menu_parentid == -1) {
                $parentMenu->children = Menu::where('menu_parentid', $parentMenu->menu_id)->get();
            }      
        }  
        return $menuCollection;*/
        $menuCollection = Menu::all();
        $menuCollection = Menu::where('menu_parentid','=', -1)->get();

        foreach ($menuCollection as $parentMenu){ 
            $secondCateogry = Menu::where('menu_parentid', $parentMenu->menu_id)->where('menu_parentid', '!=', -1)->get();  
            if(count($secondCateogry) > 0){
                $parentMenu->children = $secondCateogry;// second level menu
                foreach ($parentMenu->children as $child){  
                    $thirdCateogry = Menu::where('menu_parentid', $child->menu_id)->where('menu_parentid', '!=', 61)->get(); 
                    if(count($thirdCateogry) > 0){
                        $child->thirdChild = $thirdCateogry; // third level menu
                    }
                } 
            }
                        
        }          
                
        return $menuCollection;
    }
    function searchMenu($key)
    {
       return menu::where('menu_name', 'Like', "%$key%")
            ->orWhere('menu_description', 'Like', "%$key%")
            ->orWhere('navLink', 'Like', "%$key%")
            ->get();
    }
    function listMenus(){

            return menu::all();
        }
    }
