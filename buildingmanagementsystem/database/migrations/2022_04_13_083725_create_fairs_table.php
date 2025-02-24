<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateFairsTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        Schema::create('fairs', function (Blueprint $table) {
            $table->increments('fair_id');
            $table->unsignedInteger('building_id');
            $table->foreign('building_id')->references('building_id')->on('buildings')->onDelete('CASCADE')->onUpdate('CASCADE');  
            $table->unsignedInteger('contrat_id');
            $table->foreign('contrat_id')->references('contrat_id')->on('contrats')->onDelete('CASCADE')->onUpdate('CASCADE');  
            $table->string('periode_code',8);
            $table->string('fair_type',200); 
            $table->decimal('fair_rent', 16,3); 
            $table->decimal('fair_adjustment', 16,3); 
            $table->decimal('fair_water_bill', 16,3); 
            $table->decimal('fair_electric_bill', 16,3); 
            $table->decimal('fair_gas_bill', 16,3); 
            $table->decimal('fair_security_bill', 16,3); 
            $table->decimal('fair_utility_bill', 16,3); 
            $table->decimal('fair_other_bill', 16,3); 
            $table->decimal('fair_total_rent', 16,3); 
            $table->date('fair_issue_date'); 
            $table->date('fair_paid_date');
            $table->tinyInteger('fair_bill_status'); 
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
        Schema::dropIfExists('fairs');
    }
}
