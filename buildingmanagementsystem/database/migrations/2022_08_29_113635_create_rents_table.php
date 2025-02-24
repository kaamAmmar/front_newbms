<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRentsTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        Schema::create('rents', function (Blueprint $table) {
            $table->increments('rent_id');
            $table->unsignedInteger('contrat_id')->nullable();
            $table->foreign('contrat_id')->references('contrat_id')->on('contrats')->onDelete('CASCADE')->onUpdate('CASCADE');
            $table->string('contrat_code');
            $table->string('period_code');
            $table->date('rent_start_period');
            $table->date('rent_end_period');
            $table->decimal('rent_per_period', 20,3);
            $table->decimal('rent_fixed_charge', 20,3);
            $table->decimal('rent_total_per_period', 20,3);
            $table->integer('rent_status');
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
        Schema::dropIfExists('rents');
    }
}
