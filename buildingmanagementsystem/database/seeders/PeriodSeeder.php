<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;


class PeriodSeeder extends Seeder
{
    /**
     * Run the database seeds.
     *
     * @return void
     */
    public function run()
    {
        DB::table('periodes')->insert([

            [
                'periode_year'=> '2022',
                'periode_id' => '1',
                'period_type'=> 'M'
            ],
    
            [
                'periode_year'=> '2022',
                'periode_id' => '2',
                'period_type'=> 'B'
            ],
            [
                'periode_year'=> '2022',
                'periode_id' => '3',
                'period_type'=> 'T'
            ],
            [
                'periode_year'=> '2022',
                'periode_id' => '4',
                'period_type'=> 'Q'
            ],
            [
                'periode_year'=> '2022',
                'periode_id' => '5',
                'period_type'=> 'S'
            ],
            [
                'periode_year'=> '2022',
                'periode_id' => '6',
                'period_type'=> 'A'
            ]
            ]);
}
}
