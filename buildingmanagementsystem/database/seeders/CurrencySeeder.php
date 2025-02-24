<?php

namespace Database\Seeders;

use App\Models\currency;
use Illuminate\Database\Seeder;

class CurrencySeeder extends Seeder
{
    /**
     * Run the database seeds.
     *
     * @return void
     */
    public function run()
    {
        $currencies=[
            [
            'currency_symbole'  => '$',
            'currency_name' =>'Dollar',
            'currency_separator' => '.',
            'currency_position' => '1',
            'currency_decimal' =>'3'
            ]
            ];


            foreach ($currencies as $value) {
                currency::create($value);
            }
    }
}
