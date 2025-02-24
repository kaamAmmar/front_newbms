<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateUtilityBillTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        Schema::create('utility_bill', function (Blueprint $table) {
            $table->increments('utility_id');
            $table->unsignedInteger('building_id');
            $table->foreign('building_id')->references('building_id')->on('buildings')->onDelete('CASCADE')->onUpdate('CASCADE');
            $table->decimal('utilbil_water_bill', 20,3); 
            $table->decimal('utilbil_electric_bill', 20,3); 
            $table->decimal('utilbil_gas_bill', 20,3); 
            $table->decimal('utilbil_security_bill', 20,3); 
            $table->decimal('utilbil_utility_bill', 20,3); 
            $table->decimal('utilbil_other_bill', 20,3); 
            $table->decimal('utilbil_total_rent', 20,3); 
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     *
     * @return void
     */
    public function down()
    {
        Schema::dropIfExists('utility_bill');
    }
}
