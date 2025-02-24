<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateContratsTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        Schema::create('contrats', function (Blueprint $table) {
            $table->increments('contrat_id');
            $table->unsignedInteger('tenant_id')->nullable();
            $table->foreign('tenant_id')->references('user_id')->on('users')->onDelete('set null');
            $table->unsignedInteger('unit_id')->nullable();
            $table->foreign('unit_id')->references('unit_id')->on('unites')->onDelete('set null');
            $table->string('periode_code',8);
            $table->string('contrat_code',20);
            $table->string('contrat_libelle',200);
            $table->unsignedInteger('contrat_parentid')->nullable();
            $table->decimal('contrat_advance', 20,3); 
            $table->decimal('contrat_first_paiment');
            $table->decimal('contrat_rent_per_perid', 20,3); 
            $table->date('contrat_start_date'); 
            $table->date('contrat_end_date'); 
            $table->date('contrat_souscription_date')->nullable();
            $table->string('contrat_status',50);
            $table->string('contrat_periodicity', 30); 
            $table->decimal('contrat_fixed_charge',20,3); 
            $table->string('contrat_modalite_rupture', 1000)->nullable(); 
            $table->tinyInteger('contrat_share')->nullable();
            $table->date('contrat_reminder_date')->nullable();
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
        Schema::dropIfExists('contrats');
    }
}
