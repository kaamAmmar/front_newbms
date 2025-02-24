<?php

namespace Database\Seeders;

use App\Models\Floor;
use Illuminate\Database\Seeder;

class FloorSeeder extends Seeder
{
    /**
     * Run the database seeds.
     *
     * @return void
     */
    public function run()
    {
        $floor=[
            [
            'building_id'=>'1',
            'floor_name'=>'etage1',
            'floor_num'=>'15',
            'floor_elevator'=>'1',
            'floor_area'=>'452',
            'floor_added_date'=>'2023-02-28',
           
            ],
            [
                'building_id'=>'1',
                'floor_name'=>'etage2',
                'floor_num'=>'16',
                'floor_elevator'=>'1',
                'floor_area'=>'1215',
                'floor_added_date'=>'2023-03-03',
                
            ],
            [
                'building_id'=>'1',
                'floor_name'=>'etage3',
                'floor_num'=>'17',
                'floor_elevator'=>'1',
                'floor_area'=>'121',
                'floor_added_date'=>'2023-03-09',
                
            ],
            [
                    'building_id'=>'1',
                    'floor_name'=>'etage4',
                    'floor_num'=>'18',
                    'floor_elevator'=>'0',
                    'floor_area'=>'200',
                    'floor_added_date'=>'2023-03-09',
                    
            ]
            ];
            foreach ($floor as $key => $value) {
                Floor::create($value);
            }
    }
}
