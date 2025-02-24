<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateOwnerUnitRelationTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        Schema::create('owner_unit_relation', function (Blueprint $table) {
            $table->unsignedInteger('owner_id')->nullable();
            $table->foreign('owner_id')->references('user_id')->on('users')->onDelete('CASCADE')->onUpdate('CASCADE'); 
            $table->unsignedInteger('unit_id')->nullable();
            $table->foreign('unit_id')->references('unit_id')->on('unites')->onDelete('CASCADE')->onUpdate('CASCADE'); 
        });
    }

    /**
     * Reverse the migrations.
     *
     * @return void
     */
    public function down()
    {
        Schema::dropIfExists('owner_unit_relation');
    }
}
