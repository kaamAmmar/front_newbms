<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateUnitesTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        if(!Schema::hasTable('unites')){
        Schema::create('unites', function (Blueprint $table) {
            $table->increments('unit_id');
            $table->unsignedInteger('building_id');
            $table->foreign('building_id')->references('building_id')->on('buildings')->onDelete('CASCADE')->onUpdate('CASCADE');
            $table->unsignedInteger('floor_id');
            $table->foreign('floor_id')->references('floor_id')->on('floors')->onDelete('CASCADE')->onUpdate('CASCADE');  
            $table->unsignedInteger('user_id');
            $table->string('type_unit');
            $table->foreign('user_id')->references('user_id')->on('users')->onDelete('CASCADE')->onUpdate('CASCADE'); 
            $table->string('unit_name',200);
            $table->decimal('unit_rent_per_month', 20,3); 
            $table->tinyinteger('unit_status');
            $table->integer('unit_roomnumber');
            $table->integer('frais_percent');
            $table->string('unit_pictures');
            $table->date('unit_added_date')->format("yyyy-MM-dd");
            $table->timestamps();
        });
    }
}

    /**
     * Reverse the migrations.
     *
     * @return void
     */
    public function down()
    {
        Schema::table('unites', function (Blueprint $table) {
            $table->dropForeign(['type_id']);
            $table->dropForeign(['floor_id']);
            $table->dropForeign(['building_id']);

        });


    }
}
