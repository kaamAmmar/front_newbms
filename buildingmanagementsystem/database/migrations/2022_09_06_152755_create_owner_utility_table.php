<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateOwnerUtilityTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        Schema::create('owner_utility', function (Blueprint $table) {
            $table->increments('ownutil_id');
            $table->unsignedInteger('building_id')->nullable();
            $table->foreign('building_id')->references('building_id')->on('buildings')->onDelete('CASCADE')->onUpdate('CASCADE');
            $table->string('periode_code',8);
            $table->unsignedInteger('unit_id')->nullable();
            $table->foreign('unit_id')->references('unit_id')->on('unites')->onDelete('CASCADE')->onUpdate('CASCADE'); 
            $table->decimal('ownutil_rent', 20,3); 
            $table->decimal('ownutil_water', 20,3); 
            $table->decimal('ownutil_electric_bill', 20,3); 
            $table->decimal('ownutil_gas_bill', 20,3); 
            $table->decimal('ownutil_security_bill', 20,3); 
            $table->decimal('ownutil_utility_bill', 20,3); 
            $table->decimal('ownutil_other_bill', 20,3); 
            $table->decimal('ownutil_total', 20,3); 
            $table->dateTime('ownutil_issue_date')->format("yyyy-MM-dd h:m:s");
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
        Schema::dropIfExists('owner_utility');
    }
}
