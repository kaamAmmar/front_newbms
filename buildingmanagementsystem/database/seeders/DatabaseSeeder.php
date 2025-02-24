<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     *
     * @return void
     */
    public function run()
    {
        
        $this->call(MenuSeeder::class);
        $this->call(FieldsTableSeeder::class);
        $this->call(TablesTableSeeder::class);
        $this->call(ValTypeSeeder::class);
        $this->call(BuildingsSeeder::class);
        $this->call(UserSeeder::class);
        $this->call(FloorSeeder::class);
        $this->call(UnitSeeder::class);
        $this->call(ContratSeeder::class);
        $this->call(CurrencySeeder::class);
        $this->call(SettingsSeeder::class);
    }
}
