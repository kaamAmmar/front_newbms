<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateMaintenanceCostsTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        Schema::create('maintenance_costs', function (Blueprint $table) {
            $table->increments('maintc_id');
            $table->unsignedInteger('building_id');
            $table->foreign('building_id')->references('building_id')->on('buildings')->onDelete('CASCADE')->onUpdate('CASCADE');
            $table->unsignedInteger('periode_code');
            $table->string('maintc_title',200);
            $table->dateTime('maintc_date')->format("yyyy-MM-dd h:m:s");
            $table->decimal('maintc_amount', 20,3); 
            $table->string('maintc_details',200);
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
        Schema::dropIfExists('maintenance_costs');
    }
}
