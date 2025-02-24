<?php

namespace Database\Seeders;

use App\Models\setting;
use Illuminate\Database\Seeder;

class SettingsSeeder extends Seeder
{
    /**
     * Run the database seeds.
     *
     * @return void
     */
    public function run()
    {
          $settings=[
            [
            'currency_id' => "1",
            ]
            ];


            foreach ($settings as $value) {
                setting::create($value);
            }
    }

}
