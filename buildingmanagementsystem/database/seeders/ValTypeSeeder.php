<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class ValTypeSeeder extends Seeder
{
    /**
     * Run the database seeds.
     *
     * @return void
     */
    public function run()
    {
        DB::table('value_type')->insert([
            [
                'type_code' => 'PERIOD',
                'valtype_value' => 'M',
                'valtype_lib' => 'Monthly',
                'valtype_system' =>'1',
            ],
            [
                'type_code' => 'PERIOD',
                'valtype_value' => 'B',
                'valtype_lib' => 'Bimonthly',
                'valtype_system' =>'1',
            ],
            [
                'type_code' => 'PERIOD',
                'valtype_value' => 'T',
                'valtype_lib' => 'Trimestriel',
                'valtype_system' =>'1',
            ],
            [
                'type_code' => 'PERIOD',
                'valtype_value' => 'Q',
                'valtype_lib' => 'Quarterly',
                'valtype_system' =>'1',
            ],
            [
                'type_code' => 'PERIOD',
                'valtype_value' => 'S',
                'valtype_lib' => 'Semester',
                'valtype_system' =>'1',
            ],
            [
                'type_code' => 'PERIOD',
                'valtype_value' => 'A',
                'valtype_lib' => 'Annual',
                'valtype_system' =>'1',
            ],
            [
                'type_code' => 'UNITTYP',
                'valtype_value' => 'A',
                'valtype_lib' => 'Appartment',
                'valtype_system' =>'1',
            ],
            [
                'type_code' => 'UNITTYP',
                'valtype_value' => 'H',
                'valtype_lib' => 'House',
                'valtype_system' =>'1',
            ],
            [
                'type_code' => 'UNITTYP',
                'valtype_value' => 'S',
                'valtype_lib' => 'Store',
                'valtype_system' =>'1',
            ],
            [
                'type_code' => 'UNITTYP',
                'valtype_value' => 'O',
                'valtype_lib' => 'Office',
                'valtype_system' =>'1',
            ],            
            [
                'type_code' => 'USERTYP',
                'valtype_value' => 'S',
                'valtype_lib' => 'Super admin',
                'valtype_system' =>'1',
            ], 
            [
                'type_code' => 'USERTYP',
                'valtype_value' => 'A',
                'valtype_lib' => 'Admin',
                'valtype_system' =>'1',
            ], 
            [
                'type_code' => 'USERTYP',
                'valtype_value' => 'T',
                'valtype_lib' => 'Tenant',
                'valtype_system' =>'1',
            ], 
            [
                'type_code' => 'USERTYP',
                'valtype_value' => 'O',
                'valtype_lib' => 'Owner',
                'valtype_system' =>'1',
            ], 
            [
                'type_code' => 'USERTYP',
                'valtype_value' => 'E',
                'valtype_lib' => 'Employee',
                'valtype_system' =>'1',
            ], 
        ]);    }
}
