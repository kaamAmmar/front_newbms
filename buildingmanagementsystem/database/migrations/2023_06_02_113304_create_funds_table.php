<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateFundsTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
       
        Schema::create('funds', function (Blueprint $table) {
            $table->increments('fund_id');
            $table->unsignedInteger('building_id');
            $table->foreign('building_id')->references('building_id')->on('buildings')->onDelete('CASCADE')->onUpdate('CASCADE'); 
            $table->unsignedInteger('owner_id');
            $table->foreign('owner_id')->references('user_id')->on('users')->onDelete('CASCADE')->onUpdate('CASCADE'); 
            $table->string('periode_code',8);
            $table->date('fund_date');
            $table->bigInteger('fund_amount');
            $table->string('fund_purpose',400);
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
        Schema::dropIfExists('funds');
    }
}
