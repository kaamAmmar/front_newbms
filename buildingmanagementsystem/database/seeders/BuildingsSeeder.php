<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class BuildingsSeeder extends Seeder
{
    /**
     * Run the database seeds.
     *
     * @return void
     */
    public function run()
    {
        DB::table("buildings")->insert([
            [
                 "building_name" => "Gold Tower", 
                 "building_email"=>"gold-tower@gold.com",
                 "building_contact_number"=>"22565985",
                 "building_address"=>"Tunis",
                 "building_security_guard_mobile"=>"99562458", 
                 "building_secrataty_mobile"=>"99568777", 
                 "building_moderator_mobile"=>"98777555",
                 "building_make_year"=>"2023", 
                 "building_image"=>"https://cdn.pixabay.com/photo/2020/02/16/20/29/nyc-4854718__480.jpg", 
                 "building_status" => 1 , 
                 "building_company_name" => "yyyyyy" ,
                 "building_company_phone" => "95666211",  
                 "building_company_address" => "Tunis",
                 "building_rule" =>"rule 1"
            ],
            [
                "building_name" => "Silver Tower", 
                "building_email"=>"silver@silver.com",
                "building_contact_number"=>"22565985",
                "building_address"=>"Tunis",
                "building_security_guard_mobile"=>"99562458", 
                "building_secrataty_mobile"=>"99568777", 
                "building_moderator_mobile"=>"98777555",
                "building_make_year"=>"2023", 
                "building_image"=>"https://cdn.pixabay.com/photo/2020/02/16/20/29/nyc-4854718__480.jpg", 
                "building_status" => 1 , 
                "building_company_name" => "yyyyyy" ,
                "building_company_phone" => "95666211",  
                "building_company_address" => "Tunis",
                "building_rule" =>"rule 2"
           ]
            ]);
    }
}
